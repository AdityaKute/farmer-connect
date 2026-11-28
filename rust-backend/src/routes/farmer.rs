use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde_json::json;
use std::sync::Arc;

use crate::{auth::middleware::AuthUser, models::user::UpdateProfile, AppState};

fn require_farmer(auth: &AuthUser) -> Option<(StatusCode, Json<serde_json::Value>)> {
    if auth.role != "FARMER" {
        Some((
            StatusCode::FORBIDDEN,
            Json(json!({ "error": "Forbidden", "message": "FARMER role required" })),
        ))
    } else {
        None
    }
}

/// GET /api/farmer/dashboard
pub async fn dashboard(auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_farmer(&auth) {
        return err;
    }

    (StatusCode::OK, Json(json!({
        "weather": {
            "condition": "Partly Cloudy",
            "temperature": 28,
            "humidity": 65,
            "wind": "12 km/h NW",
            "forecast": [
                { "day": "Mon", "condition": "Sunny",        "high": 32, "low": 21 },
                { "day": "Tue", "condition": "Cloudy",       "high": 29, "low": 20 },
                { "day": "Wed", "condition": "Rainy",        "high": 25, "low": 18 },
                { "day": "Thu", "condition": "Partly Cloudy","high": 27, "low": 19 },
                { "day": "Fri", "condition": "Sunny",        "high": 31, "low": 22 }
            ]
        },
        "marketPrices": [
            { "crop": "Onion",       "price": 1850, "change": "+5.2%",  "market": "Rahuri APMC" },
            { "crop": "Tomato",      "price": 2200, "change": "-2.1%",  "market": "Sangamner APMC" },
            { "crop": "Wheat",       "price": 2150, "change": "+1.8%",  "market": "Ahmednagar APMC" },
            { "crop": "Soybean",     "price": 4800, "change": "+0.5%",  "market": "Kopargaon APMC" },
            { "crop": "Sugarcane",   "price":  350, "change": "0.0%",   "market": "Shrirampur APMC" }
        ],
        "recentUpdates": [
            { "id": 1, "type": "ALERT",   "title": "Heavy Rain Advisory",         "summary": "Heavy rainfall expected in Ahmednagar district in the next 48 hours.", "date": "2024-01-15" },
            { "id": 2, "type": "MARKET",  "title": "Onion Prices Rising",          "summary": "Onion prices have increased by 15% at Rahuri APMC this week.",         "date": "2024-01-14" },
            { "id": 3, "type": "SCHEME",  "title": "PM-KISAN 16th Installment",    "summary": "16th installment of PM-KISAN scheme to be released next week.",         "date": "2024-01-13" }
        ]
    })))
}

/// GET /api/farmer/updates
pub async fn updates(auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_farmer(&auth) {
        return err;
    }

    (StatusCode::OK, Json(json!([
        {
            "id": 1,
            "type": "ALERT",
            "title": "Heavy Rain Advisory",
            "summary": "Heavy rainfall expected in Ahmednagar district in the next 48 hours. Farmers are advised to harvest mature crops immediately.",
            "date": "2024-01-15",
            "isRead": false
        },
        {
            "id": 2,
            "type": "MARKET",
            "title": "Onion Prices Rising",
            "summary": "Onion prices have increased by 15% at Rahuri APMC this week due to lower arrivals from Karnataka.",
            "date": "2024-01-14",
            "isRead": false
        },
        {
            "id": 3,
            "type": "SCHEME",
            "title": "PM-KISAN 16th Installment",
            "summary": "The 16th installment of PM-KISAN scheme amounting to ₹2000 will be released next week. Ensure your bank details are updated.",
            "date": "2024-01-13",
            "isRead": true
        },
        {
            "id": 4,
            "type": "ADVISORY",
            "title": "Pest Alert: Fall Armyworm",
            "summary": "Fall armyworm infestation reported in neighboring districts. Use recommended pesticides and monitor crops closely.",
            "date": "2024-01-12",
            "isRead": true
        }
    ])))
}

/// GET /api/farmer/market-rates
pub async fn market_rates(auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_farmer(&auth) {
        return err;
    }

    (StatusCode::OK, Json(json!([
        { "id": 1, "crop": "Onion",     "unit": "Quintal", "minPrice": 1600, "maxPrice": 2100, "avgPrice": 1850, "market": "Rahuri APMC",       "date": "2024-01-15", "change": "+5.2%" },
        { "id": 2, "crop": "Tomato",    "unit": "Quintal", "minPrice": 1900, "maxPrice": 2500, "avgPrice": 2200, "market": "Sangamner APMC",     "date": "2024-01-15", "change": "-2.1%" },
        { "id": 3, "crop": "Wheat",     "unit": "Quintal", "minPrice": 2000, "maxPrice": 2300, "avgPrice": 2150, "market": "Ahmednagar APMC",    "date": "2024-01-15", "change": "+1.8%" },
        { "id": 4, "crop": "Soybean",   "unit": "Quintal", "minPrice": 4600, "maxPrice": 5000, "avgPrice": 4800, "market": "Kopargaon APMC",     "date": "2024-01-15", "change": "+0.5%" },
        { "id": 5, "crop": "Sugarcane", "unit": "Tonne",   "minPrice":  320, "maxPrice":  380, "avgPrice":  350, "market": "Shrirampur APMC",    "date": "2024-01-15", "change": "0.0%"  },
        { "id": 6, "crop": "Grapes",    "unit": "Quintal", "minPrice": 4000, "maxPrice": 7000, "avgPrice": 5500, "market": "Nashik APMC",         "date": "2024-01-15", "change": "+8.3%" },
        { "id": 7, "crop": "Cotton",    "unit": "Quintal", "minPrice": 6500, "maxPrice": 7200, "avgPrice": 6850, "market": "Aurangabad APMC",    "date": "2024-01-15", "change": "-1.2%" }
    ])))
}

/// PUT /api/farmer/profile
pub async fn update_profile(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<UpdateProfile>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer(&auth) {
        return err;
    }

    if let Some(name) = payload.name {
        let result = sqlx::query(
            "UPDATE users SET name = $1 WHERE id = $2",
        )
        .bind(&name)
        .bind(auth.id)
        .execute(&state.db)
        .await;

        match result {
            Ok(_) => {
                return (StatusCode::OK, Json(json!({ "message": "Profile updated", "name": name })));
            }
            Err(e) => {
                tracing::error!("Error updating profile: {}", e);
                return (
                    StatusCode::INTERNAL_SERVER_ERROR,
                    Json(json!({ "error": "Failed to update profile" })),
                );
            }
        }
    }

    (StatusCode::OK, Json(json!({ "message": "No changes" })))
}
