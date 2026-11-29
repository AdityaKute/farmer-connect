use axum::{
    extract::{Path, Query, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use serde_json::json;
use sqlx::FromRow;
use std::collections::HashMap;
use std::sync::Arc;
use uuid::Uuid;

use crate::{
    auth::middleware::AuthUser,
    error::{api_error, Paginated},
    models::user::{UpdateProfile, User, USER_SELECT_COLS},
    AppState,
};

fn require_farmer_or_admin(auth: &AuthUser) -> Option<(StatusCode, Json<serde_json::Value>)> {
    if auth.role != "FARMER" && auth.role != "ADMIN" {
        Some(api_error(
            StatusCode::FORBIDDEN,
            "FORBIDDEN",
            "Active farmer or admin account required",
            None,
        ))
    } else {
        None
    }
}

pub(crate) fn validate_profile(payload: &UpdateProfile) -> HashMap<String, String> {
    let mut fields = HashMap::new();
    if let Some(name) = payload.full_name.as_ref().or(payload.name.as_ref()) {
        let length = name.trim().chars().count();
        if !(2..=80).contains(&length) {
            fields.insert(
                "fullName".into(),
                "Full name must be between 2 and 80 characters".into(),
            );
        }
    }

    for (field, value) in [
        ("district", payload.district.as_ref()),
        ("taluka", payload.taluka.as_ref()),
        ("village", payload.village.as_ref()),
    ] {
        if let Some(value) = value {
            let length = value.trim().chars().count();
            if !(1..=120).contains(&length) {
                fields.insert(
                    field.into(),
                    format!("{} must be between 1 and 120 characters", field),
                );
            }
        }
    }

    if let Some(acres) = payload.land_acres {
        if !acres.is_finite() || !(0.0..=500.0).contains(&acres) {
            fields.insert(
                "landAcres".into(),
                "Land area must be between 0 and 500 acres".into(),
            );
        }
    }

    if let Some(irrigation) = payload.irrigation.as_deref() {
        const IRRIGATION_TYPES: [&str; 8] = [
            "विहीर",
            "ठिबक",
            "ठिबक सिंचन",
            "कालवा",
            "पाऊस (कोरडवाहू)",
            "पावसावर आधारित",
            "तुषार",
            "शेततळे",
        ];
        if !IRRIGATION_TYPES.contains(&irrigation.trim()) {
            fields.insert("irrigation".into(), "Choose a valid irrigation type".into());
        }
    }

    fields
}

pub const MARKET_RATE_COLS: &str = "id, crop, crop_en, COALESCE(NULLIF(name_mr, ''), crop) AS name_mr, COALESCE(NULLIF(name_en, ''), crop_en) AS name_en, COALESCE(NULLIF(market_name_mr, ''), market_name) AS market_name_mr, COALESCE(NULLIF(market_name_en, ''), market_name) AS market_name_en, district, taluka, market_name, unit, min_price, max_price, avg_price, change_pct, verified, updated_at";

pub const UPDATE_COLS: &str = "id, category, COALESCE(NULLIF(category_en, ''), category) AS category_en, tone, title, COALESCE(NULLIF(name_mr, ''), title) AS name_mr, COALESCE(NULLIF(name_en, ''), title) AS name_en, summary, COALESCE(NULLIF(summary_en, ''), summary) AS summary_en, location, urgent, published, published_at";

#[derive(Debug, Serialize, FromRow)]
pub struct MarketRateRow {
    pub id: Uuid,
    pub crop: String,
    pub crop_en: String,
    pub name_mr: String,
    pub name_en: String,
    pub market_name_mr: String,
    pub market_name_en: String,
    pub district: String,
    pub taluka: String,
    pub market_name: String,
    pub unit: String,
    pub min_price: i64,
    pub max_price: i64,
    pub avg_price: i64,
    pub change_pct: String,
    pub verified: bool,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Serialize, FromRow)]
pub struct MarketDirectoryRow {
    pub id: i64,
    pub name: String,
    pub name_mr: String,
    pub name_en: String,
    pub location_id: Option<i64>,
    pub distance_km: Option<f64>,
    pub district: Option<String>,
    pub taluka: Option<String>,
}

#[derive(Debug, Serialize, FromRow)]
pub struct UpdateRow {
    pub id: Uuid,
    pub category: String,
    pub category_en: String,
    pub tone: String,
    pub title: String,
    pub name_mr: String,
    pub name_en: String,
    pub summary: String,
    pub summary_en: String,
    pub location: String,
    pub urgent: bool,
    pub published: bool,
    pub published_at: DateTime<Utc>,
}

#[derive(Debug, Serialize, FromRow)]
pub struct PollRow {
    pub id: Uuid,
    pub question: String,
    pub district: String,
    pub ends_at: DateTime<Utc>,
    pub closed: bool,
}

#[derive(Debug, Serialize, FromRow)]
pub struct PollOptionRow {
    pub id: Uuid,
    pub poll_id: Uuid,
    pub label: String,
    pub votes: i64,
}

#[derive(Debug, Serialize, FromRow)]
pub struct CampaignRow {
    pub id: Uuid,
    pub title: String,
    pub beneficiary: String,
    pub location: String,
    pub story: String,
    pub goal_amount: i64,
    pub raised_amount: i64,
    pub contributor_count: i64,
    pub verified: bool,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct MarketFilterQuery {
    pub crop: Option<String>,
    pub market: Option<String>,
    pub district: Option<String>,
    pub taluka: Option<String>,
    pub from: Option<String>,
    pub to: Option<String>,
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct HistoryQuery {
    pub id: Option<Uuid>,
    pub crop: Option<String>,
    pub range: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct UpdatesFilterQuery {
    pub category: Option<String>,
    pub q: Option<String>,
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct PageOnlyQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct VoteRequest {
    #[serde(rename = "optionId")]
    pub option_id: Uuid,
}

/// GET /api/farmer/dashboard
pub async fn dashboard(State(state): State<Arc<AppState>>, auth: AuthUser) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err;
    }

    let user_sql = format!("SELECT {USER_SELECT_COLS} FROM users WHERE id = $1");
    let user = sqlx::query_as::<_, User>(&user_sql)
        .bind(auth.id)
        .fetch_optional(&state.db)
        .await
        .ok()
        .flatten();

    let market_sql =
        format!("SELECT {MARKET_RATE_COLS} FROM market_rates ORDER BY updated_at DESC LIMIT 4");
    let market_highlights = sqlx::query_as::<_, MarketRateRow>(&market_sql)
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

    let updates_sql = format!(
        "SELECT {UPDATE_COLS} FROM updates WHERE published = TRUE ORDER BY urgent DESC, published_at DESC LIMIT 3"
    );
    let updates_preview = sqlx::query_as::<_, UpdateRow>(&updates_sql)
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

    (
        StatusCode::OK,
        Json(json!({
            "farmer": user.as_ref().map(|u| u.name.clone()).unwrap_or_else(|| "शेतकरी".to_string()),
            "district": user.as_ref().and_then(|u| u.district.clone()).unwrap_or_else(|| "Ahmednagar".to_string()),
            "taluka": user.as_ref().and_then(|u| u.taluka.clone()).unwrap_or_else(|| "Rahuri".to_string()),
            "village": user.as_ref().and_then(|u| u.village.clone()).unwrap_or_else(|| "राहुरी".to_string()),
            "weatherConfigured": state.config.weather_api_key.is_some(),
            "marketPrices": market_highlights,
            "recentUpdates": updates_preview,
        })),
    )
}

/// GET /api/markets
pub async fn list_markets_directory(State(state): State<Arc<AppState>>) -> impl IntoResponse {
    let items = sqlx::query_as::<_, MarketDirectoryRow>(
        r#"SELECT m.id, m.name,
                  COALESCE(NULLIF(m.name_mr, ''), m.name) AS name_mr,
                  COALESCE(NULLIF(m.name_en, ''), m.name) AS name_en,
                  m.location_id, m.distance_km, l.district, l.taluka
           FROM markets m
           LEFT JOIN locations l ON l.id = m.location_id
           ORDER BY m.name ASC"#,
    )
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (StatusCode::OK, Json(json!({ "items": items })))
}

/// GET /api/market-prices (and /api/farmer/market-rates)
pub async fn market_rates(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<MarketFilterQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(10).clamp(1, 50);
    let offset = (page - 1) * page_size;
    let crop = q
        .crop
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty() && s != "सर्व");
    let market = q
        .market
        .map(|s| format!("%{}%", s.trim().to_lowercase()))
        .filter(|s| s != "%%");
    let district = q
        .district
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty() && s != "सर्व");
    let taluka = q
        .taluka
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty() && s != "सर्व");
    let from_dt = q
        .from
        .as_deref()
        .and_then(|d| NaiveDate::parse_from_str(d, "%Y-%m-%d").ok())
        .and_then(|d| d.and_hms_opt(0, 0, 0))
        .map(|dt| DateTime::<Utc>::from_naive_utc_and_offset(dt, Utc));
    let to_dt =
        q.to.as_deref()
            .and_then(|d| NaiveDate::parse_from_str(d, "%Y-%m-%d").ok())
            .and_then(|d| d.and_hms_opt(23, 59, 59))
            .map(|dt| DateTime::<Utc>::from_naive_utc_and_offset(dt, Utc));

    let total: i64 = sqlx::query_scalar(
        r#"SELECT COUNT(*) FROM market_rates
           WHERE ($1::text IS NULL OR crop = $1 OR crop_en = $1 OR name_mr = $1 OR name_en = $1)
             AND ($2::text IS NULL OR LOWER(market_name) LIKE $2 OR LOWER(COALESCE(market_name_en, '')) LIKE $2)
             AND ($3::text IS NULL OR district = $3)
             AND ($4::text IS NULL OR taluka = $4)
             AND ($5::timestamptz IS NULL OR updated_at >= $5)
             AND ($6::timestamptz IS NULL OR updated_at <= $6)"#,
    )
    .bind(&crop)
    .bind(&market)
    .bind(&district)
    .bind(&taluka)
    .bind(from_dt)
    .bind(to_dt)
    .fetch_one(&state.db)
    .await
    .unwrap_or(0);

    let rates_sql = format!(
        r#"SELECT {MARKET_RATE_COLS}
           FROM market_rates
           WHERE ($1::text IS NULL OR crop = $1 OR crop_en = $1 OR name_mr = $1 OR name_en = $1)
             AND ($2::text IS NULL OR LOWER(market_name) LIKE $2 OR LOWER(COALESCE(market_name_en, '')) LIKE $2)
             AND ($3::text IS NULL OR district = $3)
             AND ($4::text IS NULL OR taluka = $4)
             AND ($5::timestamptz IS NULL OR updated_at >= $5)
             AND ($6::timestamptz IS NULL OR updated_at <= $6)
           ORDER BY updated_at DESC
           LIMIT $7 OFFSET $8"#
    );
    let items = sqlx::query_as::<_, MarketRateRow>(&rates_sql)
        .bind(&crop)
        .bind(&market)
        .bind(&district)
        .bind(&taluka)
        .bind(from_dt)
        .bind(to_dt)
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

/// GET /api/farmer/market-rates/{id}/history?range=7d|30d
pub async fn market_rate_history(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Query(q): Query<HistoryQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }
    build_history_response(&state, Some(id), None, q.range).await
}

/// GET /api/market-prices/history?id=...&crop=...&range=7d|30d
pub async fn market_prices_history(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<HistoryQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }
    build_history_response(&state, q.id, q.crop, q.range).await
}

async fn build_history_response(
    state: &AppState,
    id: Option<Uuid>,
    crop: Option<String>,
    range: Option<String>,
) -> axum::response::Response {
    let rate = if let Some(rate_id) = id {
        let sql = format!("SELECT {MARKET_RATE_COLS} FROM market_rates WHERE id = $1");
        sqlx::query_as::<_, MarketRateRow>(&sql)
            .bind(rate_id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten()
    } else if let Some(c) = crop {
        let sql = format!(
            "SELECT {MARKET_RATE_COLS} FROM market_rates WHERE crop = $1 OR crop_en = $1 OR name_mr = $1 OR name_en = $1 ORDER BY updated_at DESC LIMIT 1"
        );
        sqlx::query_as::<_, MarketRateRow>(&sql)
            .bind(c)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten()
    } else {
        let sql =
            format!("SELECT {MARKET_RATE_COLS} FROM market_rates ORDER BY updated_at DESC LIMIT 1");
        sqlx::query_as::<_, MarketRateRow>(&sql)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten()
    };

    let Some(rate) = rate else {
        return api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Market rate not found",
            None,
        )
        .into_response();
    };

    let range_val = range.unwrap_or_else(|| "7d".to_string());
    let base = rate.avg_price;
    let points = if range_val == "30d" {
        vec![
            json!({ "label": "W1", "price": base - 320 }),
            json!({ "label": "W2", "price": base - 210 }),
            json!({ "label": "W3", "price": base - 90 }),
            json!({ "label": "W4", "price": base }),
        ]
    } else {
        vec![
            json!({ "label": "सोम", "price": base - 240 }),
            json!({ "label": "मंगळ", "price": base - 180 }),
            json!({ "label": "बुध", "price": base - 200 }),
            json!({ "label": "गुरु", "price": base - 110 }),
            json!({ "label": "शुक्र", "price": base - 140 }),
            json!({ "label": "शनि", "price": base - 50 }),
            json!({ "label": "आज", "price": base }),
        ]
    };

    (
        StatusCode::OK,
        Json(json!({
            "rate": rate,
            "range": range_val,
            "points": points,
        })),
    )
        .into_response()
}

/// GET /api/farmer/updates
pub async fn updates(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<UpdatesFilterQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(10).clamp(1, 50);
    let offset = (page - 1) * page_size;
    let cat = q
        .category
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty() && s != "सर्व");
    let query =
        q.q.map(|s| format!("%{}%", s.trim().to_lowercase()))
            .filter(|s| s != "%%");

    let total: i64 = sqlx::query_scalar(
        r#"SELECT COUNT(*) FROM updates
           WHERE published = TRUE
             AND ($1::text IS NULL OR category = $1)
             AND ($2::text IS NULL OR LOWER(title || ' ' || summary) LIKE $2)"#,
    )
    .bind(&cat)
    .bind(&query)
    .fetch_one(&state.db)
    .await
    .unwrap_or(0);

    let updates_sql = format!(
        r#"SELECT {UPDATE_COLS}
           FROM updates
           WHERE published = TRUE
             AND ($1::text IS NULL OR category = $1 OR category_en = $1)
             AND ($2::text IS NULL OR LOWER(title || ' ' || summary || ' ' || COALESCE(name_en, '') || ' ' || COALESCE(summary_en, '')) LIKE $2)
           ORDER BY urgent DESC, published_at DESC
           LIMIT $3 OFFSET $4"#
    );
    let items = sqlx::query_as::<_, UpdateRow>(&updates_sql)
        .bind(&cat)
        .bind(&query)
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

/// GET /api/farmer/updates/{id}
pub async fn update_detail(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let detail_sql =
        format!("SELECT {UPDATE_COLS} FROM updates WHERE id = $1 AND published = TRUE");
    let item = sqlx::query_as::<_, UpdateRow>(&detail_sql)
        .bind(id)
        .fetch_optional(&state.db)
        .await
        .ok()
        .flatten();

    match item {
        Some(row) => (StatusCode::OK, Json(json!(row))).into_response(),
        None => {
            api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Update not found", None).into_response()
        }
    }
}

/// PUT / PATCH /api/farmer/profile
pub async fn update_profile(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<UpdateProfile>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }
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

    let update_sql = format!(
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
    let result = sqlx::query_as::<_, User>(&update_sql)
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
        Ok(Some(u)) => (StatusCode::OK, Json(json!(u))).into_response(),
        Ok(None) => {
            api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "User not found", None).into_response()
        }
        Err(e) => {
            tracing::error!("Failed to update profile: {}", e);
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

/// GET /api/polls (and /api/farmer/polls)
pub async fn list_polls(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<PageOnlyQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(10).clamp(1, 50);
    let offset = (page - 1) * page_size;

    let total: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM polls")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let polls = sqlx::query_as::<_, PollRow>(
        "SELECT id, question, district, ends_at, closed FROM polls ORDER BY created_at DESC LIMIT $1 OFFSET $2",
    )
    .bind(page_size)
    .bind(offset)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    let mut items = Vec::new();
    for p in polls {
        let options = sqlx::query_as::<_, PollOptionRow>(
            "SELECT id, poll_id, label, votes FROM poll_options WHERE poll_id = $1 ORDER BY id",
        )
        .bind(p.id)
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

        let selected: Option<Uuid> = sqlx::query_scalar(
            "SELECT option_id FROM poll_votes WHERE poll_id = $1 AND user_id = $2",
        )
        .bind(p.id)
        .bind(auth.id)
        .fetch_optional(&state.db)
        .await
        .ok()
        .flatten();

        let total_votes: i64 = options.iter().map(|o| o.votes).sum();
        let days_left = (p.ends_at - Utc::now()).num_days().max(0);

        items.push(json!({
            "id": p.id,
            "question": p.question,
            "district": p.district,
            "endsAt": p.ends_at,
            "daysLeft": days_left,
            "closed": p.closed || days_left == 0,
            "voted": selected.is_some(),
            "selectedOptionId": selected,
            "totalVotes": total_votes,
            "options": options,
        }));
    }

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

/// POST /api/polls/{id}/vote (and /api/farmer/polls/{id}/vote)
pub async fn vote_poll(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<VoteRequest>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let poll = sqlx::query_as::<_, PollRow>(
        "SELECT id, question, district, ends_at, closed FROM polls WHERE id = $1",
    )
    .bind(id)
    .fetch_optional(&state.db)
    .await
    .ok()
    .flatten();

    let Some(poll) = poll else {
        return api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Poll not found", None)
            .into_response();
    };

    if poll.closed || poll.ends_at < Utc::now() {
        return api_error(
            StatusCode::BAD_REQUEST,
            "POLL_CLOSED",
            "This poll is already closed",
            None,
        )
        .into_response();
    }

    let mut tx = match state.db.begin().await {
        Ok(t) => t,
        Err(_) => {
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "DB transaction failed",
                None,
            )
            .into_response();
        }
    };

    let inserted = sqlx::query_scalar::<_, Uuid>(
        r#"INSERT INTO poll_votes (poll_id, user_id, option_id)
           VALUES ($1, $2, $3)
           ON CONFLICT (poll_id, user_id) DO NOTHING
           RETURNING option_id"#,
    )
    .bind(id)
    .bind(auth.id)
    .bind(payload.option_id)
    .fetch_optional(&mut *tx)
    .await;

    match inserted {
        Ok(Some(_)) => {}
        Ok(None) => {
            return api_error(
                StatusCode::CONFLICT,
                "ALREADY_VOTED",
                "You have already voted in this poll",
                None,
            )
            .into_response();
        }
        Err(_) => {
            return api_error(
                StatusCode::BAD_REQUEST,
                "VALIDATION_ERROR",
                "Invalid poll option",
                None,
            )
            .into_response();
        }
    }

    let updated =
        sqlx::query("UPDATE poll_options SET votes = votes + 1 WHERE id = $1 AND poll_id = $2")
            .bind(payload.option_id)
            .bind(id)
            .execute(&mut *tx)
            .await;

    if matches!(updated, Ok(r) if r.rows_affected() == 0) {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Invalid poll option",
            None,
        )
        .into_response();
    }

    let _ = tx.commit().await;
    poll_results_response(&state, id, Some(payload.option_id)).await
}

/// GET /api/polls/{id}/results
pub async fn poll_results(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }
    let selected: Option<Uuid> =
        sqlx::query_scalar("SELECT option_id FROM poll_votes WHERE poll_id = $1 AND user_id = $2")
            .bind(id)
            .bind(auth.id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    poll_results_response(&state, id, selected).await
}

async fn poll_results_response(
    state: &AppState,
    id: Uuid,
    selected: Option<Uuid>,
) -> axum::response::Response {
    let poll = sqlx::query_as::<_, PollRow>(
        "SELECT id, question, district, ends_at, closed FROM polls WHERE id = $1",
    )
    .bind(id)
    .fetch_optional(&state.db)
    .await
    .ok()
    .flatten();

    let Some(poll) = poll else {
        return api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Poll not found", None)
            .into_response();
    };

    let options = sqlx::query_as::<_, PollOptionRow>(
        "SELECT id, poll_id, label, votes FROM poll_options WHERE poll_id = $1 ORDER BY id",
    )
    .bind(id)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    let total_votes: i64 = options.iter().map(|o| o.votes).sum();

    (
        StatusCode::OK,
        Json(json!({
            "id": poll.id,
            "question": poll.question,
            "district": poll.district,
            "closed": poll.closed,
            "voted": selected.is_some(),
            "selectedOptionId": selected,
            "totalVotes": total_votes,
            "options": options,
        })),
    )
        .into_response()
}

/// GET /api/campaigns (and /api/farmer/campaigns)
pub async fn list_campaigns(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<PageOnlyQuery>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(10).clamp(1, 50);
    let offset = (page - 1) * page_size;

    let total: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM campaigns")
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let items = sqlx::query_as::<_, CampaignRow>(
        r#"SELECT id, title, beneficiary, location, story, goal_amount, raised_amount, contributor_count, verified, created_at
           FROM campaigns
           ORDER BY created_at DESC
           LIMIT $1 OFFSET $2"#,
    )
    .bind(page_size)
    .bind(offset)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(json!({
            "items": items,
            "page": page,
            "page_size": page_size,
            "total": total,
            "paymentConfigured": state.config.payment_key_id.is_some() && state.config.payment_key_secret.is_some(),
        })),
    )
        .into_response()
}

/// GET /api/campaigns/{id}
pub async fn campaign_detail(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    if let Some(err) = require_farmer_or_admin(&auth) {
        return err.into_response();
    }

    let campaign = sqlx::query_as::<_, CampaignRow>(
        r#"SELECT id, title, beneficiary, location, story, goal_amount, raised_amount, contributor_count, verified, created_at
           FROM campaigns WHERE id = $1"#,
    )
    .bind(id)
    .fetch_optional(&state.db)
    .await
    .ok()
    .flatten();

    match campaign {
        Some(c) => (
            StatusCode::OK,
            Json(json!({
                "campaign": c,
                "paymentConfigured": state.config.payment_key_id.is_some() && state.config.payment_key_secret.is_some(),
            })),
        )
            .into_response(),
        None => api_error(StatusCode::NOT_FOUND, "NOT_FOUND", "Campaign not found", None)
            .into_response(),
    }
}

#[cfg(test)]
mod tests {
    use super::validate_profile;
    use crate::models::user::UpdateProfile;

    #[test]
    fn profile_is_complete_with_required_fields_and_supported_irrigation() {
        let profile = UpdateProfile {
            name: None,
            full_name: Some("Farmer Name".into()),
            district: Some("Ahmednagar".into()),
            taluka: Some("Rahuri".into()),
            village: Some("Village".into()),
            crops: None,
            land_acres: Some(4.5),
            irrigation: Some("ठिबक सिंचन".into()),
        };
        assert!(validate_profile(&profile).is_empty());
    }

    #[test]
    fn profile_rejects_out_of_range_land_and_unknown_irrigation() {
        let profile = UpdateProfile {
            name: None,
            full_name: Some("A".into()),
            district: None,
            taluka: None,
            village: None,
            crops: None,
            land_acres: Some(501.0),
            irrigation: Some("unknown".into()),
        };
        let errors = validate_profile(&profile);
        assert!(errors.contains_key("fullName"));
        assert!(errors.contains_key("landAcres"));
        assert!(errors.contains_key("irrigation"));
    }
}
