use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;

use crate::{
    models::location::{Location, Market},
    AppState,
};

/// GET /api/locations
/// Returns all locations from the database.
pub async fn list_locations(State(state): State<Arc<AppState>>) -> impl IntoResponse {
    let result = sqlx::query_as::<_, Location>(
        r#"SELECT id, state, district, taluka, level
           FROM locations
           ORDER BY state, district, taluka"#,
    )
    .fetch_all(&state.db)
    .await;

    match result {
        Ok(locations) => (StatusCode::OK, Json(json!(locations))),
        Err(e) => {
            tracing::error!("Error fetching locations: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to fetch locations" })),
            )
        }
    }
}

/// GET /api/locations/{id}/markets
/// Returns markets for the given location id from the database.
pub async fn list_markets(
    State(state): State<Arc<AppState>>,
    Path(id): Path<i64>,
) -> impl IntoResponse {
    let result = sqlx::query_as::<_, Market>(
        r#"SELECT id, name, location_id, distance_km
           FROM markets
           WHERE location_id = $1
           ORDER BY name"#,
    )
    .bind(id)
    .fetch_all(&state.db)
    .await;

    match result {
        Ok(markets) => (StatusCode::OK, Json(json!(markets))),
        Err(e) => {
            tracing::error!("Error fetching markets for location {}: {}", id, e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "error": "Failed to fetch markets" })),
            )
        }
    }
}
