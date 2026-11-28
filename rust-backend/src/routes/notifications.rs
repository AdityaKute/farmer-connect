use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;

use crate::{auth::middleware::AuthUser, AppState};

/// GET /api/notifications
pub async fn list_notifications(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
) -> impl IntoResponse {
    let result = sqlx::query_as::<_, crate::models::notification::Notification>(
        r#"SELECT id, user_id, title, message, read
           FROM notifications
           WHERE user_id = $1
           ORDER BY id DESC"#,
    )
    .bind(auth.id)
    .fetch_all(&state.db)
    .await;

    match result {
        Ok(notifications) => (StatusCode::OK, Json(json!(notifications))),
        Err(e) => {
            tracing::error!("Error fetching notifications: {}", e);
            // Return empty array gracefully if table doesn't exist yet
            (StatusCode::OK, Json(json!([])))
        }
    }
}
