use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;

use crate::AppState;

/// GET /api/locations
/// Returns a hardcoded list of Maharashtra locations.
pub async fn list_locations(_state: State<Arc<AppState>>) -> impl IntoResponse {
    let locations = json!([
        { "id": 1, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Rahuri",       "level": "taluka" },
        { "id": 2, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Sangamner",    "level": "taluka" },
        { "id": 3, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Nevasa",       "level": "taluka" },
        { "id": 4, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Shrirampur",   "level": "taluka" },
        { "id": 5, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Kopargaon",    "level": "taluka" },
        { "id": 6, "state": "Maharashtra", "district": "Ahmednagar", "taluka": "Pathardi",     "level": "taluka" },
        { "id": 7, "state": "Maharashtra", "district": "Nashik",     "taluka": "Nashik",       "level": "taluka" },
        { "id": 8, "state": "Maharashtra", "district": "Nashik",     "taluka": "Niphad",       "level": "taluka" },
        { "id": 9, "state": "Maharashtra", "district": "Pune",       "taluka": "Pune City",    "level": "taluka" },
        { "id": 10,"state": "Maharashtra", "district": "Pune",       "taluka": "Baramati",     "level": "taluka" }
    ]);

    (StatusCode::OK, Json(locations))
}

/// GET /api/locations/{id}/markets
/// Returns 3 markets for the given location id.
pub async fn list_markets(Path(id): Path<i64>) -> impl IntoResponse {
    let markets = json!([
        {
            "id": id * 10 + 1,
            "name": format!("APMC Market {}-A", id),
            "locationId": id,
            "distanceKm": 8.0
        },
        {
            "id": id * 10 + 2,
            "name": format!("APMC Market {}-B", id),
            "locationId": id,
            "distanceKm": 23.5
        },
        {
            "id": id * 10 + 3,
            "name": format!("Private Market {}-C", id),
            "locationId": id,
            "distanceKm": 31.0
        }
    ]);

    (StatusCode::OK, Json(markets))
}
