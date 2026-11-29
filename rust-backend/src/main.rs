use axum::{
    extract::{DefaultBodyLimit, State},
    http::{HeaderValue, Method, StatusCode},
    response::IntoResponse,
    routing::{get, patch, post, put},
    Json, Router,
};
use chrono::{DateTime, Utc};
use serde_json::json;
use sqlx::PgPool;
use std::sync::{Arc, Mutex};
use std::{collections::HashMap, net::SocketAddr};
use tower_http::{
    cors::{Any, CorsLayer},
    request_id::{MakeRequestUuid, PropagateRequestIdLayer, SetRequestIdLayer},
    trace::TraceLayer,
};

mod auth;
mod config;
mod db;
mod error;
mod models;
mod routes;

use config::Config;

pub struct AppState {
    pub db: PgPool,
    pub config: Config,
    pub otp_store: Arc<Mutex<HashMap<String, String>>>,
    pub rate_limits: Arc<Mutex<HashMap<String, Vec<DateTime<Utc>>>>>,
    pub http: reqwest::Client,
}

async fn health(State(state): State<Arc<AppState>>) -> impl IntoResponse {
    match sqlx::query_scalar::<_, i32>("SELECT 1")
        .fetch_one(&state.db)
        .await
    {
        Ok(_) => (
            StatusCode::OK,
            Json(json!({
                "status": "ok",
                "database": "up",
                "timestamp": Utc::now().to_rfc3339(),
            })),
        ),
        Err(e) => {
            tracing::error!("Database health check failed: {}", e);
            (
                StatusCode::SERVICE_UNAVAILABLE,
                Json(json!({
                    "status": "error",
                    "database": "down",
                    "timestamp": Utc::now().to_rfc3339(),
                })),
            )
        }
    }
}

#[tokio::main]
async fn main() {
    dotenvy::dotenv().ok();

    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "farmer_connect=info,tower_http=info".into()),
        )
        .init();

    let config = Config::from_env().unwrap_or_else(|e| {
        eprintln!("Configuration error: {e}");
        std::process::exit(1);
    });

    tracing::info!("Connecting to PostgreSQL...");
    let db_pool = db::pool::create_pool(&config.database_url)
        .await
        .expect("Failed to connect to PostgreSQL. Is the database running?");
    tracing::info!("Database connection established");

    let shared_state = Arc::new(AppState {
        db: db_pool,
        config: config.clone(),
        otp_store: Arc::new(Mutex::new(HashMap::new())),
        rate_limits: Arc::new(Mutex::new(HashMap::new())),
        http: reqwest::Client::builder()
            .timeout(std::time::Duration::from_secs(15))
            .build()
            .expect("HTTP client init failed"),
    });

    let cors = if config.cors_allowed_origins.iter().any(|o| o == "*") {
        CorsLayer::new()
            .allow_origin(Any)
            .allow_methods([
                Method::GET,
                Method::POST,
                Method::PUT,
                Method::PATCH,
                Method::DELETE,
            ])
            .allow_headers(Any)
    } else {
        let origins: Vec<HeaderValue> = config
            .cors_allowed_origins
            .iter()
            .filter_map(|o| HeaderValue::from_str(o).ok())
            .collect();
        CorsLayer::new()
            .allow_origin(origins)
            .allow_methods([
                Method::GET,
                Method::POST,
                Method::PUT,
                Method::PATCH,
                Method::DELETE,
            ])
            .allow_headers([
                axum::http::header::CONTENT_TYPE,
                axum::http::header::AUTHORIZATION,
            ])
            .allow_credentials(true)
    };

    let app = Router::new()
        .route("/health", get(health))
        // Auth & Onboarding
        .route("/api/auth/otp/request", post(routes::auth::otp_request))
        .route("/api/auth/otp/verify", post(routes::auth::otp_verify))
        .route("/api/auth/register", post(routes::auth::register_farmer))
        .route("/api/auth/refresh", post(routes::auth::refresh_session))
        .route("/api/auth/logout", post(routes::auth::logout))
        .route("/api/support/tickets", post(routes::support::create_ticket))
        .route(
            "/api/auth/me",
            get(routes::auth::me)
                .put(routes::auth::update_me)
                .patch(routes::auth::update_me),
        )
        // Locations & Markets Directory
        .route("/api/locations", get(routes::locations::list_locations))
        .route(
            "/api/locations/:id/markets",
            get(routes::locations::list_markets),
        )
        .route("/api/markets", get(routes::farmer::list_markets_directory))
        // Weather
        .route(
            "/api/weather/current",
            get(routes::weather::current_weather),
        )
        // Farmer Features & Canonical Section 4 Paths
        .route("/api/farmer/dashboard", get(routes::farmer::dashboard))
        .route("/api/farmer/updates", get(routes::farmer::updates))
        .route(
            "/api/farmer/updates/:id",
            get(routes::farmer::update_detail),
        )
        .route("/api/market-prices", get(routes::farmer::market_rates))
        .route(
            "/api/market-prices/history",
            get(routes::farmer::market_prices_history),
        )
        .route(
            "/api/farmer/market-rates",
            get(routes::farmer::market_rates),
        )
        .route(
            "/api/farmer/market-rates/:id/history",
            get(routes::farmer::market_rate_history),
        )
        .route(
            "/api/farmer/profile",
            put(routes::farmer::update_profile).patch(routes::farmer::update_profile),
        )
        .route("/api/polls", get(routes::farmer::list_polls))
        .route("/api/polls/:id/vote", post(routes::farmer::vote_poll))
        .route("/api/polls/:id/results", get(routes::farmer::poll_results))
        .route("/api/farmer/polls", get(routes::farmer::list_polls))
        .route(
            "/api/farmer/polls/:id/vote",
            post(routes::farmer::vote_poll),
        )
        // Fundraising & Payments
        .route("/api/campaigns", get(routes::farmer::list_campaigns))
        .route("/api/campaigns/:id", get(routes::farmer::campaign_detail))
        .route(
            "/api/campaigns/:id/contributions",
            post(routes::payments::create_contribution),
        )
        .route("/api/farmer/campaigns", get(routes::farmer::list_campaigns))
        .route(
            "/api/farmer/campaigns/:id/contribute",
            post(routes::payments::create_contribution),
        )
        .route(
            "/api/payments/webhook",
            post(routes::payments::payment_webhook),
        )
        .route(
            "/api/contributions/:id/receipt",
            get(routes::payments::get_receipt),
        )
        // Farm AI
        .route(
            "/api/ai/conversations",
            get(routes::ai::list_conversations).post(routes::ai::create_conversation),
        )
        .route(
            "/api/ai/conversations/:id",
            patch(routes::ai::rename_conversation).delete(routes::ai::delete_conversation),
        )
        .route(
            "/api/ai/conversations/:id/messages",
            get(routes::ai::list_messages).post(routes::ai::send_message),
        )
        // Notifications
        .route(
            "/api/notifications",
            get(routes::notifications::list_notifications),
        )
        .route(
            "/api/notifications/:id/read",
            patch(routes::notifications::mark_notification_read)
                .post(routes::notifications::mark_notification_read),
        )
        .route(
            "/api/notifications/read-all",
            post(routes::notifications::mark_all_read),
        )
        // Admin Features (Web only)
        .route("/api/admin/dashboard", get(routes::admin::dashboard))
        .route("/api/admin/users", get(routes::admin::list_users))
        .route(
            "/api/admin/users/:id/status",
            patch(routes::admin::update_user_status),
        )
        .route("/api/admin/reports", get(routes::admin::list_reports))
        .route(
            "/api/admin/reports/export.csv",
            get(routes::admin::export_reports_csv),
        )
        .route(
            "/api/admin/reports/:id/approve",
            post(routes::admin::approve_report),
        )
        .route(
            "/api/admin/reports/:id/reject",
            post(routes::admin::reject_report),
        )
        .route(
            "/api/admin/market-prices",
            post(routes::admin::create_market_rate),
        )
        .route(
            "/api/admin/market-prices/:id",
            put(routes::admin::update_market_rate).delete(routes::admin::delete_market_rate),
        )
        .route(
            "/api/admin/markets",
            post(routes::admin::create_market_rate),
        )
        .route("/api/admin/polls", post(routes::admin::create_poll))
        .route("/api/admin/polls/:id", put(routes::admin::update_poll))
        .route(
            "/api/admin/content",
            get(routes::admin::list_content).post(routes::admin::create_content),
        )
        .route(
            "/api/admin/content/:id",
            put(routes::admin::update_content).delete(routes::admin::delete_content),
        )
        .route(
            "/api/admin/content/:id/publish",
            post(routes::admin::publish_content),
        )
        .route(
            "/api/admin/settings",
            get(routes::admin::get_settings).put(routes::admin::update_settings),
        )
        .layer(DefaultBodyLimit::max(config.max_body_bytes))
        .layer(cors)
        .layer(TraceLayer::new_for_http())
        .layer(PropagateRequestIdLayer::x_request_id())
        .layer(SetRequestIdLayer::x_request_id(MakeRequestUuid))
        .with_state(shared_state);

    let addr = format!("{}:{}", config.host, config.server_port);
    tracing::info!("Farmer Connect API listening on http://{}", addr);

    let listener = tokio::net::TcpListener::bind(&addr)
        .await
        .unwrap_or_else(|e| panic!("Failed to bind to {addr}: {e}"));

    axum::serve(
        listener,
        app.into_make_service_with_connect_info::<SocketAddr>(),
    )
    .await
    .expect("Server encountered a fatal error");
}
