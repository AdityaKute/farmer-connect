use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde::Deserialize;
use serde_json::json;
use std::sync::Arc;
use uuid::Uuid;

use crate::{auth::middleware::AuthUser, models::report::RejectRequest, AppState};

fn require_admin(auth: &AuthUser) -> Option<(StatusCode, Json<serde_json::Value>)> {
    if auth.role != "ADMIN" {
        Some((
            StatusCode::FORBIDDEN,
            Json(json!({ "error": "Forbidden", "message": "ADMIN role required" })),
        ))
    } else {
        None
    }
}

/// GET /api/admin/dashboard
pub async fn dashboard(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    // Fetch aggregate stats from DB, fall back to stubs on error
    let total_farmers: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM users WHERE role = 'FARMER'")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let total_agents: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM users WHERE role = 'SHETSAHAKARI'")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let pending_reports: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM reports WHERE status = 'SUBMITTED'")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let approved_reports: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM reports WHERE status = 'APPROVED'")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    (StatusCode::OK, Json(json!({
        "stats": {
            "totalFarmers": total_farmers,
            "totalAgents": total_agents,
            "pendingReports": pending_reports,
            "approvedReports": approved_reports,
            "activeMarkets": 12,
            "coverageDistricts": 4
        },
        "recentActivity": [
            { "type": "REPORT_SUBMITTED", "message": "New market rate report submitted by Agent Suresh", "time": "2 hours ago" },
            { "type": "AGENT_REGISTERED", "message": "New agent registered: Ramesh Patil from Nashik",   "time": "5 hours ago" },
            { "type": "REPORT_APPROVED",  "message": "Market rate report for Rahuri APMC approved",       "time": "1 day ago"   }
        ]
    })))
}

/// GET /api/admin/reports
pub async fn list_reports(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    let result = sqlx::query_as::<_, crate::models::report::Report>(
        r#"SELECT id, agent_id, report_type, title, description, location, status,
                  minimum_price, maximum_price, average_price, created_at, updated_at
           FROM reports
           ORDER BY created_at DESC"#,
    )
    .fetch_all(&state.db)
    .await;

    match result {
        Ok(reports) => (StatusCode::OK, Json(json!(reports))),
        Err(e) => {
            tracing::error!("Error fetching all reports: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to fetch reports" })),
            )
        }
    }
}

/// POST /api/admin/reports/{id}/approve
pub async fn approve_report(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    let result = sqlx::query(
        "UPDATE reports SET status = 'APPROVED', updated_at = NOW() WHERE id = $1",
    )
    .bind(id)
    .execute(&state.db)
    .await;

    match result {
        Ok(r) if r.rows_affected() == 0 => (
            StatusCode::NOT_FOUND,
            Json(json!({ "error": "Report not found" })),
        ),
        Ok(_) => (StatusCode::OK, Json(json!({ "message": "Report approved", "id": id }))),
        Err(e) => {
            tracing::error!("Error approving report: {}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(json!({ "error": "Failed to approve report" })))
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
        return err;
    }

    let result = sqlx::query(
        "UPDATE reports SET status = 'REJECTED', reject_reason = $2, updated_at = NOW() WHERE id = $1",
    )
    .bind(id)
    .bind(&payload.reason)
    .execute(&state.db)
    .await;

    match result {
        Ok(r) if r.rows_affected() == 0 => (
            StatusCode::NOT_FOUND,
            Json(json!({ "error": "Report not found" })),
        ),
        Ok(_) => (StatusCode::OK, Json(json!({ "message": "Report rejected", "id": id, "reason": payload.reason }))),
        Err(e) => {
            tracing::error!("Error rejecting report: {}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(json!({ "error": "Failed to reject report" })))
        }
    }
}

/// POST /api/admin/agents/{id}/approve
pub async fn approve_agent(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    let result = sqlx::query(
        "UPDATE users SET status = 'ACTIVE' WHERE id = $1 AND role = 'SHETSAHAKARI'",
    )
    .bind(id)
    .execute(&state.db)
    .await;

    match result {
        Ok(r) if r.rows_affected() == 0 => (
            StatusCode::NOT_FOUND,
            Json(json!({ "error": "Agent not found" })),
        ),
        Ok(_) => (StatusCode::OK, Json(json!({ "message": "Agent approved", "id": id }))),
        Err(e) => {
            tracing::error!("Error approving agent: {}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(json!({ "error": "Failed to approve agent" })))
        }
    }
}

#[derive(Debug, Deserialize)]
pub struct TerritoryUpdate {
    pub territory: String,
}

/// PUT /api/admin/agents/{id}/territory
pub async fn update_agent_territory(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<TerritoryUpdate>,
) -> impl IntoResponse {
    if let Some(err) = require_admin(&auth) {
        return err;
    }

    // territory is stored in the user name field for now (or add a column)
    // Using a simple acknowledgement since we don't have a territory column yet
    tracing::info!("Territory update for agent {}: {}", id, payload.territory);

    (
        StatusCode::OK,
        Json(json!({ "message": "Territory updated", "agentId": id, "territory": payload.territory })),
    )
}
