use axum::{
    extract::{Path, Query, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde::Deserialize;
use serde_json::json;
use std::sync::Arc;
use uuid::Uuid;

use crate::{
    auth::middleware::AuthUser,
    error::{api_error, Paginated},
    models::notification::Notification,
    AppState,
};

#[derive(Debug, Deserialize)]
pub struct PageQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

/// GET /api/notifications
pub async fn list_notifications(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<PageQuery>,
) -> impl IntoResponse {
    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(20).clamp(1, 50);
    let offset = (page - 1) * page_size;

    let total: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM notifications WHERE user_id = $1")
        .bind(auth.id)
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let items = sqlx::query_as::<_, Notification>(
        r#"SELECT id, user_id, title, message, read
           FROM notifications
           WHERE user_id = $1
           ORDER BY created_at DESC
           LIMIT $2 OFFSET $3"#,
    )
    .bind(auth.id)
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
}

/// POST /api/notifications/{id}/read
pub async fn mark_notification_read(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    let result = sqlx::query("UPDATE notifications SET read = TRUE WHERE id = $1 AND user_id = $2")
        .bind(id)
        .bind(auth.id)
        .execute(&state.db)
        .await;

    match result {
        Ok(r) if r.rows_affected() == 0 => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Notification not found",
            None,
        )
        .into_response(),
        Ok(_) => (
            StatusCode::OK,
            Json(json!({ "message": "Notification marked as read" })),
        )
            .into_response(),
        Err(e) => {
            tracing::error!("Error marking notification as read: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to update notification",
                None,
            )
            .into_response()
        }
    }
}

/// POST /api/notifications/read-all
pub async fn mark_all_read(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    let result = sqlx::query("UPDATE notifications SET read = TRUE WHERE user_id = $1")
        .bind(auth.id)
        .execute(&state.db)
        .await;

    match result {
        Ok(_) => (
            StatusCode::OK,
            Json(json!({ "message": "All notifications marked as read" })),
        )
            .into_response(),
        Err(e) => {
            tracing::error!("Error marking all notifications as read: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to update notifications",
                None,
            )
            .into_response()
        }
    }
}
