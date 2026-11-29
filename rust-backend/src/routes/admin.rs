use axum::{
    extract::{Path, Query, State},
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::IntoResponse,
    Json,
};
use chrono::{NaiveDate, Utc};
use serde::Deserialize;
use serde_json::json;
use std::collections::HashMap;
use std::sync::Arc;
use uuid::Uuid;

use crate::{
    auth::middleware::AuthUser,
    db::audit::record_audit,
    error::{api_error, Paginated},
    models::{
        report::{RejectRequest, Report},
        user::{User, USER_SELECT_COLS},
    },
    routes::farmer::{MarketRateRow, UpdateRow, MARKET_RATE_COLS, UPDATE_COLS},
    AppState,
};

fn require_admin(auth: &AuthUser) -> Option<(StatusCode, Json<serde_json::Value>)> {
    if auth.role != "ADMIN" {
        Some(api_error(
            StatusCode::FORBIDDEN,
            "FORBIDDEN",
            "ADMIN role required",
            None,
        ))
    } else {
        None
    }
}

#[derive(Debug, Deserialize)]
pub struct AdminUsersQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
    pub q: Option<String>,
    pub status: Option<String>,
    pub role: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct AdminReportsQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
    pub status: Option<String>,
    pub report_type: Option<String>,
    pub from: Option<String>,
    pub to: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct PageQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

/// GET /api/admin/dashboard
pub async fn dashboard(State(state): State<Arc<AppState>>, auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    let db_ok = sqlx::query_scalar::<_, i32>("SELECT 1")
        .fetch_one(&state.db)
        .await
        .is_ok();

    let total_farmers: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM users WHERE role = 'FARMER'")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let pending_reports: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM reports WHERE status = 'SUBMITTED'")
            .fetch_one(&state.db)
            .await
            .unwrap_or(0);

    let approvals_today: i64 = sqlx::query_scalar(
        "SELECT COUNT(*) FROM reports WHERE status = 'APPROVED' AND updated_at >= CURRENT_DATE",
    )
    .fetch_one(&state.db)
    .await
    .unwrap_or(0);

    let active_markets: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM markets")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let total_polls: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM polls")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let coverage_districts: i64 =
        sqlx::query_scalar("SELECT COUNT(DISTINCT district) FROM locations")
            .fetch_one(&state.db)
            .await
            .unwrap_or(0);

    let activity_rows: Vec<(String, i64)> = sqlx::query_as(
        r#"SELECT TO_CHAR(d::date, 'DD Mon') AS label,
                  COALESCE(COUNT(r.id), 0) AS total
           FROM generate_series(CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE, INTERVAL '1 day') d
           LEFT JOIN reports r ON DATE(r.created_at) = d::date
           GROUP BY d::date
           ORDER BY d::date ASC"#,
    )
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    let activity_chart: Vec<_> = activity_rows
        .into_iter()
        .map(|(label, count)| json!({ "label": label, "count": count }))
        .collect();

    let recent_reports = sqlx::query_as::<_, Report>(
        r#"SELECT id, submitted_by, report_type, title, description, location, status,
                  minimum_price, maximum_price, average_price, reject_reason, created_at, updated_at
           FROM reports
           ORDER BY created_at DESC
           LIMIT 5"#,
    )
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(json!({
            "stats": {
                "totalFarmers": total_farmers,
                "pendingReports": pending_reports,
                "approvalsToday": approvals_today,
                "activeMarkets": active_markets,
                "totalPolls": total_polls,
                "coverageDistricts": coverage_districts,
            },
            "health": {
                "status": if db_ok { "healthy" } else { "degraded" },
                "database": if db_ok { "up" } else { "down" },
                "checkedAt": Utc::now().to_rfc3339(),
            },
            "activityChart": activity_chart,
            "recentActivity": recent_reports,
        })),
    )
}

/// GET /api/admin/users
pub async fn list_users(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<AdminUsersQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(15).clamp(1, 50);
    let offset = (page - 1) * page_size;
    let search =
        q.q.map(|s| format!("%{}%", s.trim().to_lowercase()))
            .filter(|s| s != "%%");
    let status = q
        .status
        .map(|s| s.trim().to_uppercase())
        .filter(|s| !s.is_empty() && s != "ALL");
    let role = q
        .role
        .map(|s| s.trim().to_uppercase())
        .filter(|s| s == "FARMER" || s == "ADMIN");

    let total: i64 = sqlx::query_scalar(
        r#"SELECT COUNT(*) FROM users
           WHERE role IN ('FARMER', 'ADMIN')
             AND ($1::text IS NULL OR status = $1)
             AND ($2::text IS NULL OR role = $2)
             AND ($3::text IS NULL OR LOWER(name || ' ' || mobile || ' ' || COALESCE(district,'')) LIKE $3)"#,
    )
    .bind(&status)
    .bind(&role)
    .bind(&search)
    .fetch_one(&state.db)
    .await
    .unwrap_or(0);

    let users_sql = format!(
        r#"SELECT {USER_SELECT_COLS}
           FROM users
           WHERE role IN ('FARMER', 'ADMIN')
             AND ($1::text IS NULL OR status = $1)
             AND ($2::text IS NULL OR role = $2)
             AND ($3::text IS NULL OR LOWER(name || ' ' || mobile || ' ' || COALESCE(district,'')) LIKE $3)
           ORDER BY created_at DESC
           LIMIT $4 OFFSET $5"#
    );
    let items = sqlx::query_as::<_, User>(&users_sql)
        .bind(&status)
        .bind(&role)
        .bind(&search)
        .bind(page_size)
        .bind(offset)
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

    (
        StatusCode::OK,
        Json(Paginated {
            items,
            page,
            page_size,
            total,
        }),
    )
        .into_response()
}

#[derive(Debug, Deserialize)]
pub struct UpdateUserStatusPayload {
    pub status: String,
    pub reason: Option<String>,
}

/// PATCH /api/admin/users/{id}/status
pub async fn update_user_status(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<UpdateUserStatusPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let next_status = payload.status.trim().to_uppercase();
    if next_status != "ACTIVE" && next_status != "SUSPENDED" {
        let mut fields = HashMap::new();
        fields.insert(
            "status".to_string(),
            "Status must be ACTIVE or SUSPENDED".to_string(),
        );
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Invalid status",
            Some(fields),
        )
        .into_response();
    }

    if id == auth.id && next_status == "SUSPENDED" {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Cannot suspend your own active administrator account",
            None,
        )
        .into_response();
    }

    let before_sql = format!("SELECT {USER_SELECT_COLS} FROM users WHERE id = $1");
    let before = sqlx::query_as::<_, User>(&before_sql)
        .bind(id)
        .fetch_optional(&state.db)
        .await
        .ok()
        .flatten();

    let Some(before_user) = before else {
        return api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "User not found", None)
            .into_response();
    };

    let reason = if next_status == "ACTIVE" {
        None
    } else {
        Some(
            payload
                .reason
                .as_deref()
                .unwrap_or("Suspended by administrator")
                .trim()
                .to_string(),
        )
    };

    let update_sql = format!(
        r#"UPDATE users SET status = $1, status_reason = $2,
             suspension_reason = CASE WHEN $1 = 'SUSPENDED' THEN $2 ELSE NULL END
           WHERE id = $3
           RETURNING {USER_SELECT_COLS}"#
    );
    let updated = sqlx::query_as::<_, User>(&update_sql)
        .bind(&next_status)
        .bind(&reason)
        .bind(id)
        .fetch_one(&state.db)
        .await;

    match updated {
        Ok(after_user) => {
            record_audit(
                &state.db,
                auth.id,
                "USER_STATUS_UPDATED",
                "user",
                &id.to_string(),
                Some(json!({ "status": before_user.status, "status_reason": before_user.status_reason })),
                Some(json!({ "status": after_user.status, "status_reason": after_user.status_reason })),
            )
            .await;
            (StatusCode::OK, Json(json!(after_user))).into_response()
        }
        Err(e) => {
            tracing::error!("Failed updating user status: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Update failed",
                None,
            )
            .into_response()
        }
    }
}

/// GET /api/admin/reports
pub async fn list_reports(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<AdminReportsQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(15).clamp(1, 50);
    let offset = (page - 1) * page_size;
    let status = q
        .status
        .map(|s| s.trim().to_uppercase())
        .filter(|s| !s.is_empty() && s != "ALL");
    let rtype = q
        .report_type
        .map(|s| s.trim().to_uppercase())
        .filter(|s| !s.is_empty() && s != "ALL");

    let total: i64 = sqlx::query_scalar(
        r#"SELECT COUNT(*) FROM reports
           WHERE ($1::text IS NULL OR status = $1)
             AND ($2::text IS NULL OR report_type = $2)"#,
    )
    .bind(&status)
    .bind(&rtype)
    .fetch_one(&state.db)
    .await
    .unwrap_or(0);

    let items = sqlx::query_as::<_, Report>(
        r#"SELECT id, submitted_by, report_type, title, description, location, status,
                  minimum_price, maximum_price, average_price, reject_reason, created_at, updated_at
           FROM reports
           WHERE ($1::text IS NULL OR status = $1)
             AND ($2::text IS NULL OR report_type = $2)
           ORDER BY created_at DESC
           LIMIT $3 OFFSET $4"#,
    )
    .bind(&status)
    .bind(&rtype)
    .bind(page_size)
    .bind(offset)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(Paginated {
            items,
            page,
            page_size,
            total,
        }),
    )
        .into_response()
}

/// POST /api/admin/reports/{id}/approve
pub async fn approve_report(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let before_status: Option<String> =
        sqlx::query_scalar("SELECT status FROM reports WHERE id = $1")
            .bind(id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    let Some(prev) = before_status else {
        return api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Report not found", None)
            .into_response();
    };

    let result =
        sqlx::query("UPDATE reports SET status = 'APPROVED', updated_at = NOW() WHERE id = $1")
            .bind(id)
            .execute(&state.db)
            .await;

    match result {
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "REPORT_APPROVED",
                "report",
                &id.to_string(),
                Some(json!({ "status": prev })),
                Some(json!({ "status": "APPROVED" })),
            )
            .await;
            (
                StatusCode::OK,
                Json(json!({ "message": "Report approved", "id": id })),
            )
                .into_response()
        }
        Err(e) => {
            tracing::error!("Error approving report: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to approve report",
                None,
            )
            .into_response()
        }
    }
}

/// POST /api/admin/reports/{id}/reject
pub async fn reject_report(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<RejectRequest>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let reason = payload.reason.trim().to_string();
    if reason.is_empty() {
        let mut fields = HashMap::new();
        fields.insert(
            "reason".to_string(),
            "Rejection reason is required".to_string(),
        );
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Rejection reason is required",
            Some(fields),
        )
        .into_response();
    }

    let before_status: Option<String> =
        sqlx::query_scalar("SELECT status FROM reports WHERE id = $1")
            .bind(id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    let Some(prev) = before_status else {
        return api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Report not found", None)
            .into_response();
    };

    let result = sqlx::query(
        "UPDATE reports SET status = 'REJECTED', reject_reason = $2, updated_at = NOW() WHERE id = $1",
    )
    .bind(id)
    .bind(&reason)
    .execute(&state.db)
    .await;

    match result {
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "REPORT_REJECTED",
                "report",
                &id.to_string(),
                Some(json!({ "status": prev })),
                Some(json!({ "status": "REJECTED", "reason": reason })),
            )
            .await;
            (
                StatusCode::OK,
                Json(json!({ "message": "Report rejected", "id": id, "reason": reason })),
            )
                .into_response()
        }
        Err(e) => {
            tracing::error!("Error rejecting report: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to reject report",
                None,
            )
            .into_response()
        }
    }
}

/// GET /api/admin/reports/export.csv?from=&to=&status=
pub async fn export_reports_csv(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<AdminReportsQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let status = q
        .status
        .map(|s| s.trim().to_uppercase())
        .filter(|s| !s.is_empty() && s != "ALL");
    let from_dt = q
        .from
        .as_deref()
        .and_then(|d| NaiveDate::parse_from_str(d, "%Y-%m-%d").ok())
        .and_then(|d| d.and_hms_opt(0, 0, 0))
        .map(|dt| chrono::DateTime::<Utc>::from_naive_utc_and_offset(dt, Utc));
    let to_dt =
        q.to.as_deref()
            .and_then(|d| NaiveDate::parse_from_str(d, "%Y-%m-%d").ok())
            .and_then(|d| d.and_hms_opt(23, 59, 59))
            .map(|dt| chrono::DateTime::<Utc>::from_naive_utc_and_offset(dt, Utc));

    let rows = sqlx::query_as::<_, Report>(
        r#"SELECT id, submitted_by, report_type, title, description, location, status,
                  minimum_price, maximum_price, average_price, reject_reason, created_at, updated_at
           FROM reports
           WHERE ($1::text IS NULL OR status = $1)
             AND ($2::timestamptz IS NULL OR created_at >= $2)
             AND ($3::timestamptz IS NULL OR created_at <= $3)
           ORDER BY created_at DESC"#,
    )
    .bind(&status)
    .bind(from_dt)
    .bind(to_dt)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    let esc = |s: &str| format!("\"{}\"", s.replace('"', "\"\""));
    let mut csv = String::from("ID,Type,Title,Location,Status,AvgPrice,CreatedAt\n");
    for r in rows {
        csv.push_str(&format!(
            "{},{},{},{},{},{},{}\n",
            r.id,
            esc(&r.report_type),
            esc(&r.title),
            esc(r.location.as_deref().unwrap_or("")),
            esc(&r.status),
            r.average_price.map(|v| v.to_string()).unwrap_or_default(),
            r.created_at.to_rfc3339()
        ));
    }

    let mut headers = HeaderMap::new();
    headers.insert(
        header::CONTENT_TYPE,
        HeaderValue::from_static("text/csv; charset=utf-8"),
    );
    headers.insert(
        header::CONTENT_DISPOSITION,
        HeaderValue::from_static("attachment; filename=\"farmer-connect-reports.csv\""),
    );
    (StatusCode::OK, headers, csv).into_response()
}

#[derive(Debug, Deserialize)]
pub struct MarketRatePayload {
    pub crop: String,
    #[serde(rename = "cropEn")]
    pub crop_en: Option<String>,
    pub district: String,
    pub taluka: String,
    #[serde(rename = "marketName")]
    pub market_name: String,
    #[serde(rename = "minPrice")]
    pub min_price: i64,
    #[serde(rename = "maxPrice")]
    pub max_price: i64,
    #[serde(rename = "avgPrice")]
    pub avg_price: i64,
}

fn validate_market_payload(p: &MarketRatePayload) -> Option<(StatusCode, Json<serde_json::Value>)> {
    let mut fields = HashMap::new();
    if p.crop.trim().is_empty() {
        fields.insert("crop".to_string(), "Crop is required".to_string());
    }
    if p.market_name.trim().is_empty() {
        fields.insert(
            "marketName".to_string(),
            "Market name is required".to_string(),
        );
    }
    if p.min_price <= 0
        || p.max_price < p.min_price
        || p.avg_price < p.min_price
        || p.avg_price > p.max_price
    {
        fields.insert(
            "avgPrice".to_string(),
            "Prices must satisfy 0 < min <= avg <= max".to_string(),
        );
    }
    if fields.is_empty() {
        None
    } else {
        Some(api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Invalid market rate input",
            Some(fields),
        ))
    }
}

/// POST /api/admin/market-prices (and /api/admin/markets)
pub async fn create_market_rate(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<MarketRatePayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }
    if let Some(err) = validate_market_payload(&payload) {
        return err.into_response();
    }

    let sql = format!(
        r#"INSERT INTO market_rates (crop, crop_en, name_mr, name_en, district, taluka, market_name, unit, min_price, max_price, avg_price, change_pct, verified)
           VALUES ($1, $2, $1, $2, $3, $4, $5, 'Quintal', $6, $7, $8, '+0.0%', TRUE)
           RETURNING {MARKET_RATE_COLS}"#,
    );
    let res = sqlx::query_as::<_, MarketRateRow>(&sql)
        .bind(payload.crop.trim())
        .bind(
            payload
                .crop_en
                .unwrap_or_else(|| payload.crop.trim().to_string()),
        )
        .bind(payload.district.trim())
        .bind(payload.taluka.trim())
        .bind(payload.market_name.trim())
        .bind(payload.min_price)
        .bind(payload.max_price)
        .bind(payload.avg_price)
        .fetch_one(&state.db)
        .await;

    match res {
        Ok(rate) => {
            record_audit(
                &state.db,
                auth.id,
                "MARKET_PRICE_CREATED",
                "market_rate",
                &rate.id.to_string(),
                None,
                Some(json!(rate)),
            )
            .await;
            (StatusCode::CREATED, Json(json!(rate))).into_response()
        }
        Err(e) => {
            tracing::error!("Failed to create market rate: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to create market rate",
                None,
            )
            .into_response()
        }
    }
}

/// PUT /api/admin/market-prices/{id}
pub async fn update_market_rate(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<MarketRatePayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }
    if let Some(err) = validate_market_payload(&payload) {
        return err.into_response();
    }

    let sql = format!(
        r#"UPDATE market_rates
           SET crop = $1, crop_en = $2, name_mr = $1, name_en = $2, district = $3, taluka = $4, market_name = $5,
               min_price = $6, max_price = $7, avg_price = $8, updated_at = NOW()
           WHERE id = $9
           RETURNING {MARKET_RATE_COLS}"#,
    );
    let res = sqlx::query_as::<_, MarketRateRow>(&sql)
        .bind(payload.crop.trim())
        .bind(
            payload
                .crop_en
                .unwrap_or_else(|| payload.crop.trim().to_string()),
        )
        .bind(payload.district.trim())
        .bind(payload.taluka.trim())
        .bind(payload.market_name.trim())
        .bind(payload.min_price)
        .bind(payload.max_price)
        .bind(payload.avg_price)
        .bind(id)
        .fetch_optional(&state.db)
        .await;

    match res {
        Ok(Some(rate)) => {
            record_audit(
                &state.db,
                auth.id,
                "MARKET_PRICE_UPDATED",
                "market_rate",
                &id.to_string(),
                None,
                Some(json!(rate)),
            )
            .await;
            (StatusCode::OK, Json(json!(rate))).into_response()
        }
        Ok(None) => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Market rate not found",
            None,
        )
        .into_response(),
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Update failed",
            None,
        )
        .into_response(),
    }
}

/// DELETE /api/admin/market-prices/{id}
pub async fn delete_market_rate(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let res = sqlx::query("DELETE FROM market_rates WHERE id = $1")
        .bind(id)
        .execute(&state.db)
        .await;

    match res {
        Ok(r) if r.rows_affected() == 0 => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Market rate not found",
            None,
        )
        .into_response(),
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "MARKET_PRICE_DELETED",
                "market_rate",
                &id.to_string(),
                None,
                None,
            )
            .await;
            StatusCode::NO_CONTENT.into_response()
        }
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Delete failed",
            None,
        )
        .into_response(),
    }
}

#[derive(Debug, Deserialize)]
pub struct AdminPollPayload {
    pub question: String,
    pub district: Option<String>,
    pub options: Option<Vec<String>>,
    pub closed: Option<bool>,
}

/// POST /api/admin/polls
pub async fn create_poll(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<AdminPollPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let question = payload.question.trim().to_string();
    let opts: Vec<String> = payload
        .options
        .unwrap_or_default()
        .into_iter()
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty())
        .collect();

    if question.is_empty() || opts.len() < 2 {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Poll question and at least 2 options are required",
            None,
        )
        .into_response();
    }

    let poll_id = sqlx::query_scalar::<_, Uuid>(
        "INSERT INTO polls (question, district) VALUES ($1, $2) RETURNING id",
    )
    .bind(&question)
    .bind(payload.district.as_deref().unwrap_or("Ahmednagar"))
    .fetch_one(&state.db)
    .await;

    let Ok(poll_id) = poll_id else {
        return api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Failed creating poll",
            None,
        )
        .into_response();
    };

    for label in &opts {
        let _ = sqlx::query("INSERT INTO poll_options (poll_id, label) VALUES ($1, $2)")
            .bind(poll_id)
            .bind(label)
            .execute(&state.db)
            .await;
    }

    record_audit(
        &state.db,
        auth.id,
        "POLL_CREATED",
        "poll",
        &poll_id.to_string(),
        None,
        Some(json!({ "question": question, "options": opts })),
    )
    .await;

    (
        StatusCode::CREATED,
        Json(json!({ "id": poll_id, "question": question })),
    )
        .into_response()
}

/// PUT /api/admin/polls/{id}
pub async fn update_poll(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<AdminPollPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let res = sqlx::query(
        r#"UPDATE polls
           SET question = COALESCE(NULLIF(TRIM($1), ''), question),
               district = COALESCE($2, district),
               closed = COALESCE($3, closed)
           WHERE id = $4"#,
    )
    .bind(payload.question.trim())
    .bind(payload.district)
    .bind(payload.closed)
    .bind(id)
    .execute(&state.db)
    .await;

    match res {
        Ok(r) if r.rows_affected() == 0 => {
            api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Poll not found", None).into_response()
        }
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "POLL_UPDATED",
                "poll",
                &id.to_string(),
                None,
                Some(json!({ "closed": payload.closed })),
            )
            .await;
            (StatusCode::OK, Json(json!({ "id": id }))).into_response()
        }
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Update failed",
            None,
        )
        .into_response(),
    }
}

#[derive(Debug, Deserialize)]
pub struct ContentPayload {
    pub title: String,
    pub category: String,
    pub tone: Option<String>,
    pub summary: String,
    pub location: String,
    pub urgent: Option<bool>,
    pub published: Option<bool>,
}

/// GET /api/admin/content
pub async fn list_content(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<PageQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(15).clamp(1, 50);
    let offset = (page - 1) * page_size;

    let total: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM updates")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let list_sql =
        format!("SELECT {UPDATE_COLS} FROM updates ORDER BY published_at DESC LIMIT $1 OFFSET $2");
    let items = sqlx::query_as::<_, UpdateRow>(&list_sql)
        .bind(page_size)
        .bind(offset)
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

    (
        StatusCode::OK,
        Json(Paginated {
            items,
            page,
            page_size,
            total,
        }),
    )
        .into_response()
}

/// POST /api/admin/content
pub async fn create_content(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<ContentPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    if payload.title.trim().is_empty() || payload.summary.trim().is_empty() {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Title and summary are required",
            None,
        )
        .into_response();
    }

    let insert_sql = format!(
        r#"INSERT INTO updates (category, tone, title, name_mr, summary, location, urgent, published, created_by)
           VALUES ($1, $2, $3, $3, $4, $5, $6, $7, $8)
           RETURNING {UPDATE_COLS}"#,
    );
    let res = sqlx::query_as::<_, UpdateRow>(&insert_sql)
        .bind(payload.category.trim())
        .bind(payload.tone.as_deref().unwrap_or("blue"))
        .bind(payload.title.trim())
        .bind(payload.summary.trim())
        .bind(payload.location.trim())
        .bind(payload.urgent.unwrap_or(false))
        .bind(payload.published.unwrap_or(true))
        .bind(auth.id)
        .fetch_one(&state.db)
        .await;

    match res {
        Ok(item) => {
            record_audit(
                &state.db,
                auth.id,
                "CONTENT_CREATED",
                "content",
                &item.id.to_string(),
                None,
                Some(json!(item)),
            )
            .await;
            (StatusCode::CREATED, Json(json!(item))).into_response()
        }
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Create failed",
            None,
        )
        .into_response(),
    }
}

/// PUT /api/admin/content/{id}
pub async fn update_content(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<ContentPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let update_sql = format!(
        r#"UPDATE updates
           SET category = $1, tone = $2, title = $3, name_mr = $3, summary = $4, location = $5,
               urgent = $6, published = COALESCE($7, published), updated_at = NOW()
           WHERE id = $8
           RETURNING {UPDATE_COLS}"#,
    );
    let res = sqlx::query_as::<_, UpdateRow>(&update_sql)
        .bind(payload.category.trim())
        .bind(payload.tone.as_deref().unwrap_or("blue"))
        .bind(payload.title.trim())
        .bind(payload.summary.trim())
        .bind(payload.location.trim())
        .bind(payload.urgent.unwrap_or(false))
        .bind(payload.published)
        .bind(id)
        .fetch_optional(&state.db)
        .await;

    match res {
        Ok(Some(item)) => {
            record_audit(
                &state.db,
                auth.id,
                "CONTENT_UPDATED",
                "content",
                &id.to_string(),
                None,
                Some(json!(item)),
            )
            .await;
            (StatusCode::OK, Json(json!(item))).into_response()
        }
        Ok(None) => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Content not found",
            None,
        )
        .into_response(),
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Update failed",
            None,
        )
        .into_response(),
    }
}

/// DELETE /api/admin/content/{id}
pub async fn delete_content(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let res = sqlx::query("DELETE FROM updates WHERE id = $1")
        .bind(id)
        .execute(&state.db)
        .await;

    match res {
        Ok(r) if r.rows_affected() == 0 => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Content not found",
            None,
        )
        .into_response(),
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "CONTENT_DELETED",
                "content",
                &id.to_string(),
                None,
                None,
            )
            .await;
            StatusCode::NO_CONTENT.into_response()
        }
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Delete failed",
            None,
        )
        .into_response(),
    }
}

#[derive(Debug, Deserialize)]
pub struct PublishTogglePayload {
    pub published: Option<bool>,
}

/// POST /api/admin/content/{id}/publish
pub async fn publish_content(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    payload: Option<Json<PublishTogglePayload>>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let desired = payload.and_then(|p| p.0.published);
    let pub_sql = format!(
        r#"UPDATE updates
           SET published = COALESCE($1, NOT published),
               updated_at = NOW()
           WHERE id = $2
           RETURNING {UPDATE_COLS}"#,
    );
    let res = sqlx::query_as::<_, UpdateRow>(&pub_sql)
        .bind(desired)
        .bind(id)
        .fetch_optional(&state.db)
        .await;

    match res {
        Ok(Some(item)) => {
            record_audit(
                &state.db,
                auth.id,
                if item.published {
                    "CONTENT_PUBLISHED"
                } else {
                    "CONTENT_UNPUBLISHED"
                },
                "content",
                &id.to_string(),
                None,
                Some(json!({ "published": item.published })),
            )
            .await;
            (StatusCode::OK, Json(json!(item))).into_response()
        }
        Ok(None) => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Content not found",
            None,
        )
        .into_response(),
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Toggle failed",
            None,
        )
        .into_response(),
    }
}

#[derive(Debug, Deserialize)]
pub struct SystemSettingsPayload {
    #[serde(rename = "maintenanceMode")]
    pub maintenance_mode: bool,
    #[serde(rename = "otpExpiryMinutes")]
    pub otp_expiry_minutes: i64,
    #[serde(rename = "supportHours")]
    pub support_hours: String,
    #[serde(rename = "defaultLanguage")]
    pub default_language: String,
    #[serde(rename = "maxUploadMb")]
    pub max_upload_mb: i64,
}

/// GET /api/admin/settings
pub async fn get_settings(State(state): State<Arc<AppState>>, auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    let value: Option<serde_json::Value> =
        sqlx::query_scalar("SELECT value FROM system_settings WHERE key = 'general'")
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    (
        StatusCode::OK,
        Json(value.unwrap_or_else(|| {
            json!({
                "maintenanceMode": false,
                "otpExpiryMinutes": 5,
                "supportHours": "8am–8pm",
                "defaultLanguage": "mr",
                "maxUploadMb": 5
            })
        })),
    )
        .into_response()
}

/// PUT /api/admin/settings
pub async fn update_settings(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<SystemSettingsPayload>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err.into_response();
    }

    if payload.otp_expiry_minutes < 1
        || payload.otp_expiry_minutes > 30
        || payload.max_upload_mb < 1
    {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "OTP expiry must be 1–30 minutes and max upload >= 1 MB",
            None,
        )
        .into_response();
    }

    let before: Option<serde_json::Value> =
        sqlx::query_scalar("SELECT value FROM system_settings WHERE key = 'general'")
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    let next = json!({
        "maintenanceMode": payload.maintenance_mode,
        "otpExpiryMinutes": payload.otp_expiry_minutes,
        "supportHours": payload.support_hours.trim(),
        "defaultLanguage": if payload.default_language == "en" { "en" } else { "mr" },
        "maxUploadMb": payload.max_upload_mb,
    });

    let res = sqlx::query(
        r#"INSERT INTO system_settings (key, value, updated_at, updated_by)
           VALUES ('general', $1, NOW(), $2)
           ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, updated_at = NOW(), updated_by = EXCLUDED.updated_by"#,
    )
    .bind(&next)
    .bind(auth.id)
    .execute(&state.db)
    .await;

    match res {
        Ok(_) => {
            record_audit(
                &state.db,
                auth.id,
                "SETTINGS_UPDATED",
                "settings",
                "general",
                before,
                Some(next.clone()),
            )
            .await;
            (StatusCode::OK, Json(next)).into_response()
        }
        Err(_) => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Save settings failed",
            None,
        )
        .into_response(),
    }
}
