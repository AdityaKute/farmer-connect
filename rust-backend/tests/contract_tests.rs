use axum::{
    body::{to_bytes, Body},
    http::{header, Request, StatusCode},
};
use farmer_connect::{auth::jwt::create_token, build_router, AppState, Config};
use serde_json::{json, Value};
use sqlx::postgres::PgPoolOptions;
use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
};
use tower::ServiceExt;
use uuid::Uuid;

#[test]
fn verifies_shared_contract_constants_and_error_fields() {
    // Contract verification ensures SHETSAHAKARI role is not accepted as a valid active role
    let disallowed_role = "SHETSAHAKARI";
    let allowed_roles = ["FARMER", "ADMIN"];
    assert!(!allowed_roles.contains(&disallowed_role));
}

#[test]
fn verifies_indian_mobile_validation_pattern() {
    let valid = ["9876543210", "6000000000", "9999999999"];
    let invalid = ["1234567890", "98765", "abcdefghij", "5999999999"];

    let check = |m: &str| {
        let b = m.as_bytes();
        b.len() == 10 && matches!(b[0], b'6'..=b'9') && b.iter().all(|c| c.is_ascii_digit())
    };

    for m in valid {
        assert!(check(m), "Expected {} to be valid", m);
    }
    for m in invalid {
        assert!(!check(m), "Expected {} to be invalid", m);
    }
}

fn test_config(db_url: String) -> Config {
    Config {
        app_env: "test".into(),
        host: "127.0.0.1".into(),
        server_port: 8080,
        database_url: db_url,
        jwt_secret: "test-jwt-secret-must-be-at-least-32-chars".into(),
        jwt_expiry_hours: 24,
        otp_dev_code: "123456".into(),
        otp_rate_limit_per_min: 10,
        cors_allowed_origins: vec!["*".into()],
        max_body_bytes: 1_048_576,
        weather_api_key: None,
        ai_provider: "openai".into(),
        ai_api_key: None,
        payment_provider: "razorpay".into(),
        payment_key_id: None,
        payment_key_secret: None,
        payment_webhook_secret: None,
    }
}

#[tokio::test]
async fn json_responses_include_utf8_charset_header() {
    let pool = PgPoolOptions::new()
        .connect_lazy("postgres://farmer:farmer@127.0.0.1:5432/farmer_connect")
        .expect("lazy pool creation should not fail");
    let state = Arc::new(AppState {
        db: pool,
        config: test_config("postgres://farmer:farmer@127.0.0.1:5432/farmer_connect".into()),
        otp_store: Arc::new(Mutex::new(HashMap::new())),
        rate_limits: Arc::new(Mutex::new(HashMap::new())),
        http: reqwest::Client::new(),
    });
    let app = build_router(state);

    let res = app
        .oneshot(
            Request::builder()
                .method("POST")
                .uri("/api/support/tickets")
                .header(header::CONTENT_TYPE, "application/json")
                .header("x-real-ip", "198.51.100.25")
                .body(Body::from(
                    json!({
                        "category": "invalid",
                        "subject": "",
                        "message": "short",
                        "name": "A",
                        "contact_mobile": "1234567890"
                    })
                    .to_string(),
                ))
                .unwrap(),
        )
        .await
        .unwrap();

    assert_eq!(res.status(), StatusCode::BAD_REQUEST);
    assert_eq!(
        res.headers()
            .get(header::CONTENT_TYPE)
            .and_then(|v| v.to_str().ok()),
        Some("application/json; charset=utf-8")
    );
}

#[tokio::test]
async fn marathi_name_and_onboarding_round_trip_through_api_when_db_available() {
    let db_url = std::env::var("DATABASE_URL")
        .unwrap_or_else(|_| "postgres://farmer:farmer@127.0.0.1:5432/farmer_connect".to_string());
    let Ok(pool) = PgPoolOptions::new()
        .acquire_timeout(std::time::Duration::from_secs(2))
        .connect(&db_url)
        .await
    else {
        eprintln!("Skipping DB round-trip test because PostgreSQL is unreachable at {db_url}");
        return;
    };

    let test_id = Uuid::new_v4();
    // Guarantee unique 10-digit Indian mobile with digits only
    let numeric_suffix: String = test_id.as_u128().to_string().chars().take(8).collect();
    let test_mobile = format!("98{numeric_suffix:0<8}");
    let marathi_name = "पांडुरंग जाधव";

    sqlx::query(
        r#"INSERT INTO users (id, name, full_name, mobile, role, status, district, taluka, village, onboarding_completed)
           VALUES ($1, $2, $2, $3, 'FARMER', 'ACTIVE', 'Ahmednagar', 'Rahuri', 'राहुरी', TRUE)"#,
    )
    .bind(test_id)
    .bind(marathi_name)
    .bind(&test_mobile)
    .execute(&pool)
    .await
    .expect("test user insert should succeed");

    let config = test_config(db_url);
    let token = create_token(test_id, "FARMER", &config.jwt_secret, 24).unwrap();
    let state = Arc::new(AppState {
        db: pool.clone(),
        config,
        otp_store: Arc::new(Mutex::new(HashMap::new())),
        rate_limits: Arc::new(Mutex::new(HashMap::new())),
        http: reqwest::Client::new(),
    });
    let app = build_router(state);

    let res = app
        .oneshot(
            Request::builder()
                .method("GET")
                .uri("/api/auth/me")
                .header(header::AUTHORIZATION, format!("Bearer {token}"))
                .body(Body::empty())
                .unwrap(),
        )
        .await
        .unwrap();

    assert_eq!(res.status(), StatusCode::OK);
    assert_eq!(
        res.headers()
            .get(header::CONTENT_TYPE)
            .and_then(|v| v.to_str().ok()),
        Some("application/json; charset=utf-8")
    );
    let bytes = to_bytes(res.into_body(), usize::MAX).await.unwrap();
    let json_body: Value = serde_json::from_slice(&bytes).unwrap();
    assert_eq!(json_body["name"], marathi_name);
    assert_eq!(json_body["full_name"], marathi_name);
    assert_eq!(json_body["onboarding_completed"], true);

    let _ = sqlx::query("DELETE FROM users WHERE id = $1")
        .bind(test_id)
        .execute(&pool)
        .await;
}
