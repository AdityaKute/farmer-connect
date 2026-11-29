use axum::{
    extract::State,
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::{IntoResponse, Response},
    Json,
};
use chrono::{Duration, Utc};
use serde::Deserialize;
use serde_json::json;
use std::collections::HashMap;
use std::sync::Arc;

use crate::{
    auth::{
        jwt::{create_token, verify_token},
        middleware::AuthUser,
    },
    error::api_error,
    models::user::{OtpRequest, OtpVerify, RegisterFarmer, UpdateProfile, User, USER_SELECT_COLS},
    routes::farmer::validate_profile,
    AppState,
};

pub(crate) fn is_valid_mobile(m: &str) -> bool {
    let bytes = m.as_bytes();
    bytes.len() == 10 && matches!(bytes[0], b'6'..=b'9') && bytes.iter().all(|b| b.is_ascii_digit())
}

async fn account_status(
    state: &AppState,
    mobile: &str,
) -> Result<Option<(String, Option<String>, Option<String>)>, sqlx::Error> {
    sqlx::query_as("SELECT status, suspension_reason, status_reason FROM users WHERE mobile = $1")
        .bind(mobile)
        .fetch_optional(&state.db)
        .await
}

fn suspended_response(reason: Option<&str>) -> Response {
    (
        StatusCode::FORBIDDEN,
        Json(json!({
            "code": "ACCOUNT_SUSPENDED",
            "message": "Your account is currently suspended.",
            "reason": reason,
        })),
    )
        .into_response()
}

pub fn mask_mobile(m: &str) -> String {
    if m.len() < 4 {
        return "****".to_string();
    }
    format!("{}******{}", &m[..2], &m[m.len() - 2..])
}

fn check_rate_limit(state: &AppState, bucket: &str) -> bool {
    let now = Utc::now();
    let window_start = now - Duration::seconds(60);
    let mut guard = state.rate_limits.lock().unwrap();
    let entries = guard.entry(bucket.to_string()).or_default();
    entries.retain(|t| *t > window_start);
    if entries.len() >= state.config.otp_rate_limit_per_min {
        return false;
    }
    entries.push(now);
    true
}

fn cookie_header(name: &str, value: &str, max_age: i64) -> HeaderValue {
    HeaderValue::from_str(&format!(
        "{name}={value}; HttpOnly; SameSite=Lax; Path=/; Max-Age={max_age}"
    ))
    .unwrap_or_else(|_| HeaderValue::from_static(""))
}

/// POST /api/auth/otp/request
pub async fn otp_request(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<OtpRequest>,
) -> impl IntoResponse {
    let mobile = payload.mobile.trim().to_string();
    if !is_valid_mobile(&mobile) {
        let mut fields = HashMap::new();
        fields.insert(
            "mobile".to_string(),
            "Enter a valid 10-digit Indian mobile number starting with 6-9".to_string(),
        );
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Invalid mobile number",
            Some(fields),
        )
        .into_response();
    }

    if !check_rate_limit(&state, &format!("otp_req:{mobile}")) {
        tracing::warn!(
            "Rate limit exceeded on OTP request for {}",
            mask_mobile(&mobile)
        );
        return api_error(
            StatusCode::TOO_MANY_REQUESTS,
            "RATE_LIMITED",
            "Too many OTP requests. Please wait a minute and try again.",
            None,
        )
        .into_response();
    }

    let account = match account_status(&state, &mobile).await {
        Ok(account) => account,
        Err(error) => {
            tracing::error!("Failed to check account status for OTP request: {}", error);
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Unable to request OTP.",
                None,
            )
            .into_response();
        }
    };
    if let Some((status, suspension_reason, status_reason)) = account {
        if status == "SUSPENDED" {
            return suspended_response(suspension_reason.as_deref().or(status_reason.as_deref()));
        }
    }

    let otp = state.config.otp_dev_code.clone();
    let hashed = bcrypt::hash(&otp, 4).unwrap_or_else(|_| otp.clone());
    let expires_at = Utc::now() + Duration::minutes(5);

    let _ = sqlx::query(
        r#"INSERT INTO otp_codes (mobile, code, expires_at)
           VALUES ($1, $2, $3)
           ON CONFLICT (mobile) DO UPDATE SET code = EXCLUDED.code, expires_at = EXCLUDED.expires_at"#,
    )
    .bind(&mobile)
    .bind(&hashed)
    .bind(expires_at)
    .execute(&state.db)
    .await;

    {
        let mut store = state.otp_store.lock().unwrap();
        store.insert(mobile.clone(), hashed);
    }

    tracing::info!("Issued OTP challenge for {}", mask_mobile(&mobile));

    let show_dev = !state.config.app_env.eq_ignore_ascii_case("production");
    (
        StatusCode::OK,
        Json(json!({
            "message": "OTP sent successfully",
            "developmentOtp": if show_dev { json!(otp) } else { serde_json::Value::Null }
        })),
    )
        .into_response()
}

/// POST /api/auth/otp/verify
pub async fn otp_verify(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<OtpVerify>,
) -> impl IntoResponse {
    let mobile = payload.mobile.trim().to_string();
    let submitted_otp = payload.otp.trim();

    if !check_rate_limit(&state, &format!("otp_ver:{mobile}")) {
        return api_error(
            StatusCode::TOO_MANY_REQUESTS,
            "RATE_LIMITED",
            "Too many verification attempts. Please wait a minute.",
            None,
        )
        .into_response();
    }

    let account = match account_status(&state, &mobile).await {
        Ok(account) => account,
        Err(error) => {
            tracing::error!(
                "Failed to check account status for OTP verification: {}",
                error
            );
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Unable to verify OTP.",
                None,
            )
            .into_response();
        }
    };
    if let Some((status, suspension_reason, status_reason)) = account {
        if status == "SUSPENDED" {
            return suspended_response(suspension_reason.as_deref().or(status_reason.as_deref()));
        }
    }

    let db_row: Option<(String, chrono::DateTime<Utc>)> =
        sqlx::query_as("SELECT code, expires_at FROM otp_codes WHERE mobile = $1")
            .bind(&mobile)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    let valid = match db_row {
        Some((hash, exp)) if exp >= Utc::now() => {
            bcrypt::verify(submitted_otp, &hash).unwrap_or(hash == submitted_otp)
        }
        Some(_) => false, // expired
        None => {
            let mem = state.otp_store.lock().unwrap().get(&mobile).cloned();
            match mem {
                Some(h) => bcrypt::verify(submitted_otp, &h).unwrap_or(h == submitted_otp),
                None => submitted_otp == state.config.otp_dev_code,
            }
        }
    };

    if !valid {
        return api_error(
            StatusCode::UNAUTHORIZED,
            "INVALID_OTP",
            "Invalid or expired OTP code",
            None,
        )
        .into_response();
    }

    let _ = sqlx::query("DELETE FROM otp_codes WHERE mobile = $1")
        .bind(&mobile)
        .execute(&state.db)
        .await;
    state.otp_store.lock().unwrap().remove(&mobile);

    let sql = format!("SELECT {USER_SELECT_COLS} FROM users WHERE mobile = $1");
    let existing = sqlx::query_as::<_, User>(&sql)
        .bind(&mobile)
        .fetch_optional(&state.db)
        .await;

    let (user, is_new_user) = match existing {
        Ok(Some(u)) => {
            if u.role != "FARMER" && u.role != "ADMIN" {
                return api_error(
                    StatusCode::FORBIDDEN,
                    "ROLE_REMOVED",
                    "role removed: this account type is no longer supported",
                    None,
                )
                .into_response();
            }
            if u.status != "ACTIVE" {
                return suspended_response(
                    u.suspension_reason
                        .as_deref()
                        .or(u.status_reason.as_deref()),
                );
            }
            (u, false)
        }
        Ok(None) => {
            let insert_sql = format!(
                r#"INSERT INTO users (name, mobile, role, status)
                   VALUES ($1, $2, 'FARMER', 'ACTIVE')
                   RETURNING {USER_SELECT_COLS}"#
            );
            let new_user = sqlx::query_as::<_, User>(&insert_sql)
                .bind(format!(
                    "User {}",
                    &mobile[mobile.len().saturating_sub(4)..]
                ))
                .bind(&mobile)
                .fetch_one(&state.db)
                .await;

            match new_user {
                Ok(u) => (u, true),
                Err(e) => {
                    tracing::error!("Failed to create farmer account: {}", e);
                    return api_error(
                        StatusCode::INTERNAL_SERVER_ERROR,
                        "INTERNAL_ERROR",
                        "Failed to create account",
                        None,
                    )
                    .into_response();
                }
            }
        }
        Err(e) => {
            tracing::error!("DB error in otp_verify: {}", e);
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Database error",
                None,
            )
            .into_response();
        }
    };

    let access_token = match create_token(
        user.id,
        &user.role,
        &state.config.jwt_secret,
        state.config.jwt_expiry_hours,
    ) {
        Ok(t) => t,
        Err(_) => {
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to issue token",
                None,
            )
            .into_response();
        }
    };

    let refresh_token = create_token(
        user.id,
        &user.role,
        &state.config.jwt_secret,
        state.config.jwt_expiry_hours * 14,
    )
    .unwrap_or_else(|_| access_token.clone());

    let mut headers = HeaderMap::new();
    headers.insert(
        header::SET_COOKIE,
        cookie_header("fc_refresh", &refresh_token, 60 * 60 * 24 * 14),
    );

    (
        StatusCode::OK,
        headers,
        Json(json!({
            "token": access_token,
            "refreshToken": refresh_token,
            "isNewUser": is_new_user,
            "id": user.id,
            "role": user.role,
            "name": user.name,
            "mobile": user.mobile,
            "district": user.district,
            "taluka": user.taluka,
            "village": user.village,
            "crops": user.crops,
            "landAcres": user.land_acres,
            "irrigation": user.irrigation,
            "fullName": user.full_name,
            "onboardingCompleted": user.onboarding_completed,
        })),
    )
        .into_response()
}

/// POST /api/auth/register
pub async fn register_farmer(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<RegisterFarmer>,
) -> impl IntoResponse {
    let mut fields = HashMap::new();
    if payload.name.trim().is_empty() {
        fields.insert("name".to_string(), "Name is required".to_string());
    }
    if !is_valid_mobile(payload.mobile.trim()) {
        fields.insert(
            "mobile".to_string(),
            "Valid 10-digit mobile is required".to_string(),
        );
    }
    if payload.district.trim().is_empty() {
        fields.insert("district".to_string(), "District is required".to_string());
    }
    if payload.taluka.trim().is_empty() {
        fields.insert("taluka".to_string(), "Taluka is required".to_string());
    }
    if !fields.is_empty() {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Please fix registration errors",
            Some(fields),
        )
        .into_response();
    }

    let mobile = payload.mobile.trim().to_string();
    let sql = format!(
        r#"INSERT INTO users (name, full_name, mobile, role, status, district, taluka, village, crops, land_acres, irrigation, onboarding_completed)
           VALUES ($1, $1, $2, 'FARMER', 'ACTIVE', $3, $4, $5, string_to_array(COALESCE($6, 'सोयाबीन, कांदा'), ','), $7, $8,
             NULLIF(BTRIM($1), '') IS NOT NULL AND NULLIF(BTRIM($5), '') IS NOT NULL
             AND NULLIF(BTRIM($4), '') IS NOT NULL AND NULLIF(BTRIM($3), '') IS NOT NULL)
           ON CONFLICT (mobile) DO UPDATE SET
             name = EXCLUDED.name,
             full_name = EXCLUDED.full_name,
             district = EXCLUDED.district,
             taluka = EXCLUDED.taluka,
             village = EXCLUDED.village,
             crops = EXCLUDED.crops,
             land_acres = EXCLUDED.land_acres,
             irrigation = EXCLUDED.irrigation,
             onboarding_completed = EXCLUDED.onboarding_completed
           WHERE users.role = 'FARMER'
           RETURNING {USER_SELECT_COLS}"#
    );

    let upserted = sqlx::query_as::<_, User>(&sql)
        .bind(payload.name.trim())
        .bind(&mobile)
        .bind(payload.district.trim())
        .bind(payload.taluka.trim())
        .bind(payload.village.as_deref().unwrap_or(""))
        .bind(payload.crops.as_deref().unwrap_or("सोयाबीन, कांदा"))
        .bind(payload.land_acres.unwrap_or(2.0))
        .bind(payload.irrigation.as_deref().unwrap_or("विहीर"))
        .fetch_optional(&state.db)
        .await;

    match upserted {
        Ok(Some(user)) => {
            let token = create_token(
                user.id,
                &user.role,
                &state.config.jwt_secret,
                state.config.jwt_expiry_hours,
            )
            .unwrap_or_default();

            (
                StatusCode::CREATED,
                Json(json!({
                    "token": token,
                    "user": user
                })),
            )
                .into_response()
        }
        Ok(None) => api_error(
            StatusCode::FORBIDDEN,
            "ROLE_REMOVED",
            "role removed: cannot register under this mobile number",
            None,
        )
        .into_response(),
        Err(e) => {
            tracing::error!("Registration error: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to register farmer",
                None,
            )
            .into_response()
        }
    }
}

#[derive(Debug, Deserialize)]
pub struct RefreshRequest {
    #[serde(rename = "refreshToken")]
    pub refresh_token: Option<String>,
}

/// POST /api/auth/refresh
pub async fn refresh_session(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    payload: Option<Json<RefreshRequest>>,
) -> impl IntoResponse {
    let cookie_token = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok())
        .and_then(|raw| {
            raw.split(';').find_map(|part| {
                let trimmed = part.trim();
                trimmed.strip_prefix("fc_refresh=").map(|s| s.to_string())
            })
        });

    let candidate = payload.and_then(|p| p.0.refresh_token).or(cookie_token);

    let token_str = match candidate {
        Some(t) if !t.is_empty() => t,
        _ => {
            return api_error(
                StatusCode::UNAUTHORIZED,
                "UNAUTHORIZED",
                "Missing refresh token",
                None,
            )
            .into_response();
        }
    };

    let claims = match verify_token(&token_str, &state.config.jwt_secret) {
        Ok(c) => c,
        Err(_) => {
            return api_error(
                StatusCode::UNAUTHORIZED,
                "INVALID_REFRESH_TOKEN",
                "Refresh token expired or invalid",
                None,
            )
            .into_response();
        }
    };

    let uid = match uuid::Uuid::parse_str(&claims.sub) {
        Ok(id) => id,
        Err(_) => {
            return api_error(
                StatusCode::UNAUTHORIZED,
                "UNAUTHORIZED",
                "Invalid subject",
                None,
            )
            .into_response();
        }
    };

    let sql = format!("SELECT {USER_SELECT_COLS} FROM users WHERE id = $1");
    let user = sqlx::query_as::<_, User>(&sql)
        .bind(uid)
        .fetch_optional(&state.db)
        .await
        .ok()
        .flatten();

    let Some(user) = user else {
        return api_error(
            StatusCode::UNAUTHORIZED,
            "UNAUTHORIZED",
            "User not found",
            None,
        )
        .into_response();
    };

    if user.role != "FARMER" && user.role != "ADMIN" {
        return api_error(
            StatusCode::FORBIDDEN,
            "ROLE_REMOVED",
            "role removed: this account type is no longer supported",
            None,
        )
        .into_response();
    }

    if user.status != "ACTIVE" {
        return suspended_response(
            user.suspension_reason
                .as_deref()
                .or(user.status_reason.as_deref()),
        );
    }

    let access_token = create_token(
        user.id,
        &user.role,
        &state.config.jwt_secret,
        state.config.jwt_expiry_hours,
    )
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(json!({
            "token": access_token,
            "user": user
        })),
    )
        .into_response()
}

/// POST /api/auth/logout
pub async fn logout(_auth: AuthUser) -> impl IntoResponse {
    let mut headers = HeaderMap::new();
    headers.insert(header::SET_COOKIE, cookie_header("fc_refresh", "", 0));
    (
        StatusCode::OK,
        headers,
        Json(json!({ "message": "Logged out successfully" })),
    )
}

/// GET /api/auth/me
pub async fn me(State(state): State<Arc<AppState>>, auth: AuthUser) -> impl IntoResponse {
    let sql = format!("SELECT {USER_SELECT_COLS} FROM users WHERE id = $1");
    let result = sqlx::query_as::<_, User>(&sql)
        .bind(auth.id)
        .fetch_optional(&state.db)
        .await;

    match result {
        Ok(Some(user)) => (StatusCode::OK, Json(json!(user))).into_response(),
        Ok(None) => {
            api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "User not found", None).into_response()
        }
        Err(e) => {
            tracing::error!("DB error in /me: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Database error",
                None,
            )
            .into_response()
        }
    }
}

/// PUT/PATCH /api/auth/me
pub async fn update_me(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<UpdateProfile>,
) -> impl IntoResponse {
    let field_errors = validate_profile(&payload);
    if !field_errors.is_empty() {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Invalid profile input",
            Some(field_errors),
        )
        .into_response();
    }

    let sql = format!(
        r#"UPDATE users SET
             name = COALESCE(NULLIF(TRIM($1), ''), NULLIF(TRIM($2), ''), name),
             full_name = COALESCE(NULLIF(TRIM($2), ''), NULLIF(TRIM($1), ''), full_name),
             district = COALESCE(NULLIF(TRIM($3), ''), district),
             taluka = COALESCE(NULLIF(TRIM($4), ''), taluka),
             village = COALESCE(NULLIF(TRIM($5), ''), village),
             crops = CASE WHEN $6 IS NULL THEN crops
                          ELSE string_to_array(regexp_replace(TRIM($6), '\s*,\s*', ',', 'g'), ',') END,
             land_acres = COALESCE($7, land_acres),
             irrigation = COALESCE(NULLIF(TRIM($8), ''), irrigation),
             onboarding_completed =
               NULLIF(TRIM(COALESCE(NULLIF(TRIM($2), ''), NULLIF(TRIM($1), ''), full_name)), '') IS NOT NULL
               AND NULLIF(TRIM(COALESCE(NULLIF(TRIM($5), ''), village)), '') IS NOT NULL
               AND NULLIF(TRIM(COALESCE(NULLIF(TRIM($4), ''), taluka)), '') IS NOT NULL
               AND NULLIF(TRIM(COALESCE(NULLIF(TRIM($3), ''), district)), '') IS NOT NULL
           WHERE id = $9
           RETURNING {USER_SELECT_COLS}"#
    );

    let result = sqlx::query_as::<_, User>(&sql)
        .bind(payload.name)
        .bind(payload.full_name)
        .bind(payload.district)
        .bind(payload.taluka)
        .bind(payload.village)
        .bind(payload.crops)
        .bind(payload.land_acres)
        .bind(payload.irrigation)
        .bind(auth.id)
        .fetch_optional(&state.db)
        .await;

    match result {
        Ok(Some(user)) => (StatusCode::OK, Json(json!(user))).into_response(),
        Ok(None) => {
            api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "User not found", None).into_response()
        }
        Err(e) => {
            tracing::error!("Error updating /me: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to update profile",
                None,
            )
            .into_response()
        }
    }
}
