use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;

use crate::{
    auth::{jwt::create_token, middleware::AuthUser},
    models::user::{OtpRequest, OtpVerify},
    AppState,
};

/// POST /api/auth/otp/request
/// Accepts a mobile number, generates (or mocks) an OTP.
pub async fn otp_request(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<OtpRequest>,
) -> impl IntoResponse {
    // Validate mobile number presence
    if payload.mobile.trim().is_empty() {
        return (
            StatusCode::BAD_REQUEST,
            Json(json!({ "error": "Mobile number is required" })),
        );
    }

    // In dev mode store the configured dev OTP
    let otp = state.config.otp_dev_code.clone();
    {
        let mut store = state.otp_store.lock().unwrap();
        store.insert(payload.mobile.clone(), otp.clone());
    }

    (
        StatusCode::OK,
        Json(json!({
            "message": "OTP sent successfully",
            "developmentOtp": otp
        })),
    )
}

/// POST /api/auth/otp/verify
/// Verifies OTP and returns a JWT token with the user role.
pub async fn otp_verify(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<OtpVerify>,
) -> impl IntoResponse {
    // Check OTP
    let stored_otp = {
        let store = state.otp_store.lock().unwrap();
        store.get(&payload.mobile).cloned()
    };

    let valid = match &stored_otp {
        Some(otp) => otp == &payload.otp,
        None => payload.otp == state.config.otp_dev_code,
    };

    if !valid {
        return (
            StatusCode::UNAUTHORIZED,
            Json(json!({ "error": "Invalid OTP" })),
        );
    }

    // Remove OTP from store after use
    {
        let mut store = state.otp_store.lock().unwrap();
        store.remove(&payload.mobile);
    }

    // Look up user in DB; if not found, create a FARMER account
    let user_result = sqlx::query_as::<_, crate::models::user::User>(
        "SELECT id, name, mobile, role, status, created_at FROM users WHERE mobile = $1",
    )
    .bind(&payload.mobile)
    .fetch_optional(&state.db)
    .await;

    let user = match user_result {
        Ok(Some(u)) => u,
        Ok(None) => {
            // Auto-create new FARMER user
            let new_user = sqlx::query_as::<_, crate::models::user::User>(
                r#"INSERT INTO users (name, mobile, role, status)
                   VALUES ($1, $2, 'FARMER', 'ACTIVE')
                   RETURNING id, name, mobile, role, status, created_at"#,
            )
            .bind(format!("User {}", &payload.mobile[payload.mobile.len().saturating_sub(4)..]))
            .bind(&payload.mobile)
            .fetch_one(&state.db)
            .await;

            match new_user {
                Ok(u) => u,
                Err(e) => {
                    tracing::error!("Failed to create user: {}", e);
                    return (
                        StatusCode::INTERNAL_SERVER_ERROR,
                        Json(json!({ "error": "Failed to create user" })),
                    );
                }
            }
        }
        Err(e) => {
            tracing::error!("DB error during OTP verify: {}", e);
            return (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Database error" })),
            );
        }
    };

    // Generate JWT
    match create_token(user.id, &user.role, &state.config.jwt_secret, state.config.jwt_expiry_hours) {
        Ok(token) => (
            StatusCode::OK,
            Json(json!({
                "token": token,
                "role": user.role,
                "name": user.name,
                "mobile": user.mobile
            })),
        ),
        Err(e) => {
            tracing::error!("Token creation error: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to create token" })),
            )
        }
    }
}

/// POST /api/auth/logout
pub async fn logout(_auth: AuthUser) -> impl IntoResponse {
    // JWT is stateless; client should discard the token
    (StatusCode::OK, Json(json!({ "message": "Logged out successfully" })))
}

/// GET /api/auth/me
pub async fn me(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    let result = sqlx::query_as::<_, crate::models::user::User>(
        "SELECT id, name, mobile, role, status, created_at FROM users WHERE id = $1",
    )
    .bind(auth.id)
    .fetch_optional(&state.db)
    .await;

    match result {
        Ok(Some(user)) => (StatusCode::OK, Json(json!(user))),
        Ok(None) => (StatusCode::NOT_FOUND, Json(json!({ "error": "User not found" }))),
        Err(e) => {
            tracing::error!("DB error in /me: {}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(json!({ "error": "Database error" })))
        }
    }
}
