use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;
use uuid::Uuid;

use crate::{auth::middleware::AuthUser, models::report::CreateReport, AppState};

fn require_agent(auth: &AuthUser) -> Option<(StatusCode, Json<serde_json::Value>)> {
    if auth.role != "SHETSAHAKARI" {
        Some((
            StatusCode::FORBIDDEN,
            Json(json!({ "error": "Forbidden", "message": "SHETSAHAKARI role required" })),
        ))
    } else {
        None
    }
}

/// GET /api/agent/tasks
pub async fn get_tasks(auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_agent(&auth) {
        return err;
    }

    (StatusCode::OK, Json(json!([
        {
            "id": 1,
            "title": "Visit Rahuri Market",
            "description": "Collect weekly market rate data for Kharif crops at Rahuri APMC.",
            "dueDate": "2024-01-20",
            "priority": "HIGH",
            "status": "PENDING",
            "location": "Rahuri, Ahmednagar"
        },
        {
            "id": 2,
            "title": "Farmer Survey - Drought Impact",
            "description": "Survey 15 farmers in Nevasa taluka regarding the impact of recent drought.",
            "dueDate": "2024-01-22",
            "priority": "MEDIUM",
            "status": "IN_PROGRESS",
            "location": "Nevasa, Ahmednagar"
        },
        {
            "id": 3,
            "title": "Soil Testing Camp",
            "description": "Organize soil testing camp and collect soil samples from 20 farmers.",
            "dueDate": "2024-01-25",
            "priority": "LOW",
            "status": "PENDING",
            "location": "Sangamner, Ahmednagar"
        }
    ])))
}

/// POST /api/agent/reports
pub async fn create_report(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<CreateReport>,
) -> impl IntoResponse {
    if let Some(err) = require_agent(&auth) {
        return err;
    }

    let result = sqlx::query_as::<_, crate::models::report::Report>(
        r#"INSERT INTO reports
              (agent_id, report_type, title, description, location, status, minimum_price, maximum_price, average_price)
           VALUES ($1, $2, $3, $4, $5, 'SUBMITTED', $6, $7, $8)
           RETURNING id, agent_id, report_type, title, description, location, status,
                     minimum_price, maximum_price, average_price, created_at, updated_at"#,
    )
    .bind(auth.id)
    .bind(&payload.report_type)
    .bind(&payload.title)
    .bind(&payload.description)
    .bind(&payload.location)
    .bind(payload.minimum_price)
    .bind(payload.maximum_price)
    .bind(payload.average_price)
    .fetch_one(&state.db)
    .await;

    match result {
        Ok(report) => (StatusCode::CREATED, Json(json!(report))),
        Err(e) => {
            tracing::error!("Error creating report: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to create report" })),
            )
        }
    }
}

/// GET /api/agent/reports
pub async fn get_reports(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    if let Some(err) = require_agent(&auth) {
        return err;
    }

    let result = sqlx::query_as::<_, crate::models::report::Report>(
        r#"SELECT id, agent_id, report_type, title, description, location, status,
                  minimum_price, maximum_price, average_price, created_at, updated_at
           FROM reports
           WHERE agent_id = $1
           ORDER BY created_at DESC"#,
    )
    .bind(auth.id)
    .fetch_all(&state.db)
    .await;

    match result {
        Ok(reports) => (StatusCode::OK, Json(json!(reports))),
        Err(e) => {
            tracing::error!("Error fetching reports: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to fetch reports" })),
            )
        }
    }
}
