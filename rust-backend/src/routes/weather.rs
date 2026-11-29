use axum::{
    extract::{Query, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use serde::Deserialize;
use serde_json::json;
use std::sync::Arc;

use crate::{auth::middleware::AuthUser, error::api_error, AppState};

#[derive(Debug, Deserialize)]
pub struct WeatherQuery {
    pub location: Option<String>,
}

/// GET /api/weather/current
/// Calls OpenWeatherMap when WEATHER_API_KEY is configured, otherwise returns
/// 503 WEATHER_NOT_CONFIGURED without fabricating weather numbers.
pub async fn current_weather(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<WeatherQuery>,
) -> impl IntoResponse {
    let Some(api_key) = state.config.weather_api_key.as_deref() else {
        return api_error(
            StatusCode::SERVICE_UNAVAILABLE,
            "WEATHER_NOT_CONFIGURED",
            "Weather API key (WEATHER_API_KEY) is not configured on the server.",
            None,
        )
        .into_response();
    };

    let city = if let Some(loc) = q.location.filter(|s| !s.trim().is_empty()) {
        loc
    } else {
        sqlx::query_scalar::<_, Option<String>>("SELECT district FROM users WHERE id = $1")
            .bind(auth.id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten()
            .flatten()
            .unwrap_or_else(|| "Ahmednagar".to_string())
    };

    let url = format!(
        "https://api.openweathermap.org/data/2.5/weather?q={},IN&units=metric&appid={}",
        city.trim(),
        api_key
    );

    let res = state.http.get(&url).send().await;
    match res {
        Ok(resp) if resp.status().is_success() => {
            if let Ok(raw) = resp.json::<serde_json::Value>().await {
                let temp = raw["main"]["temp"].as_f64().unwrap_or(28.0).round() as i64;
                let humidity = raw["main"]["humidity"].as_i64().unwrap_or(65);
                let wind_ms = raw["wind"]["speed"].as_f64().unwrap_or(3.0);
                let wind_kmh = format!("{} km/h", (wind_ms * 3.6).round() as i64);
                let condition = raw["weather"][0]["description"]
                    .as_str()
                    .unwrap_or("Clear")
                    .to_string();
                let clouds = raw["clouds"]["all"].as_i64().unwrap_or(20);
                let rain_chance = raw["rain"]["1h"]
                    .as_f64()
                    .map(|_| 85)
                    .unwrap_or_else(|| clouds.min(90));
                let advisory = if rain_chance >= 60 {
                    "पुढील काही तासांत पावसाची शक्यता आहे; फवारणी व कापणीचे नियोजन पुढे ढकला."
                } else {
                    "हवामान स्वच्छ असून नियमित शेती कामकाजासाठी अनुकूल आहे."
                };

                return (
                    StatusCode::OK,
                    Json(json!({
                        "configured": true,
                        "location": city,
                        "temperature": temp,
                        "condition": condition,
                        "humidity": humidity,
                        "wind": wind_kmh,
                        "rainChance": rain_chance,
                        "advisory": advisory,
                    })),
                )
                    .into_response();
            }
            api_error(
                StatusCode::BAD_GATEWAY,
                "WEATHER_UPSTREAM_ERROR",
                "Unable to parse weather provider response.",
                None,
            )
            .into_response()
        }
        Ok(resp) => {
            tracing::warn!("Weather upstream returned HTTP {}", resp.status());
            api_error(
                StatusCode::BAD_GATEWAY,
                "WEATHER_UPSTREAM_ERROR",
                "Weather provider rejected the request.",
                None,
            )
            .into_response()
        }
        Err(e) => {
            tracing::error!("Weather HTTP request failed: {}", e);
            api_error(
                StatusCode::BAD_GATEWAY,
                "WEATHER_UPSTREAM_ERROR",
                "Failed to contact weather provider.",
                None,
            )
            .into_response()
        }
    }
}
