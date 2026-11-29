use axum::{
    extract::{ConnectInfo, State},
    http::{HeaderMap, StatusCode},
    response::IntoResponse,
    Json,
};
use chrono::{DateTime, Duration, Utc};
use serde_json::json;
use std::{collections::HashMap, net::SocketAddr, sync::Arc};
use uuid::Uuid;

use crate::{
    error::api_error, models::support::CreateSupportTicket, routes::auth::is_valid_mobile, AppState,
};

const CATEGORIES: [&str; 4] = ["account", "prices", "app", "other"];
const RATE_WINDOW: Duration = Duration::hours(1);
const RATE_LIMIT: usize = 5;

fn validate_ticket(ticket: &CreateSupportTicket) -> HashMap<String, String> {
    let mut fields = HashMap::new();
    if !CATEGORIES.contains(&ticket.category.trim()) {
        fields.insert("category".into(), "Choose a valid support category".into());
    }

    let subject_len = ticket.subject.trim().chars().count();
    if !(1..=60).contains(&subject_len) {
        fields.insert(
            "subject".into(),
            "Subject must be between 1 and 60 characters".into(),
        );
    }

    let message_len = ticket.message.trim().chars().count();
    if !(10..=1000).contains(&message_len) {
        fields.insert(
            "message".into(),
            "Message must be between 10 and 1000 characters".into(),
        );
    }

    let name_len = ticket.name.trim().chars().count();
    if !(2..=80).contains(&name_len) {
        fields.insert(
            "name".into(),
            "Name must be between 2 and 80 characters".into(),
        );
    }

    if !is_valid_mobile(ticket.contact_mobile.trim()) {
        fields.insert(
            "contact_mobile".into(),
            "Enter a valid 10-digit Indian mobile number starting with 6-9".into(),
        );
    }
    fields
}

fn allow_ticket(
    ip: &str,
    now: DateTime<Utc>,
    buckets: &mut HashMap<String, Vec<DateTime<Utc>>>,
) -> bool {
    let cutoff = now - RATE_WINDOW;
    buckets.retain(|_, entries| {
        entries.retain(|submitted| *submitted > cutoff);
        !entries.is_empty()
    });
    let bucket = buckets.entry(format!("support:{ip}")).or_default();
    if bucket.len() >= RATE_LIMIT {
        return false;
    }
    bucket.push(now);
    true
}

fn can_submit_ticket(state: &AppState, ip: &str, now: DateTime<Utc>) -> Result<bool, String> {
    let mut rate_limits = state
        .rate_limits
        .lock()
        .map_err(|error| error.to_string())?;
    Ok(allow_ticket(ip, now, &mut rate_limits))
}

fn extract_client_ip(headers: &HeaderMap, peer: Option<ConnectInfo<SocketAddr>>) -> String {
    if let Some(real_ip) = headers.get("x-real-ip").and_then(|v| v.to_str().ok()) {
        let trimmed = real_ip.trim();
        if !trimmed.is_empty() {
            return trimmed.to_string();
        }
    }
    if let Some(forwarded) = headers.get("x-forwarded-for").and_then(|v| v.to_str().ok()) {
        if let Some(first) = forwarded.split(',').next().map(str::trim) {
            if !first.is_empty() {
                return first.to_string();
            }
        }
    }
    peer.map(|c| c.0.ip().to_string())
        .unwrap_or_else(|| "127.0.0.1".to_string())
}

pub async fn create_ticket(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    peer: Option<ConnectInfo<SocketAddr>>,
    Json(payload): Json<CreateSupportTicket>,
) -> impl IntoResponse {
    let now = Utc::now();
    let client_ip = extract_client_ip(&headers, peer);
    let allowed = match can_submit_ticket(&state, &client_ip, now) {
        Ok(allowed) => allowed,
        Err(error) => {
            tracing::error!("Support rate-limit lock poisoned: {}", error);
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Unable to submit the support request.",
                None,
            )
            .into_response();
        }
    };
    if !allowed {
        return api_error(
            StatusCode::TOO_MANY_REQUESTS,
            "RATE_LIMITED",
            "Too many support requests. Please try again later.",
            None,
        )
        .into_response();
    }

    let field_errors = validate_ticket(&payload);
    if !field_errors.is_empty() {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Please fix the support request details.",
            Some(field_errors),
        )
        .into_response();
    }

    let ticket_id = sqlx::query_scalar::<_, Uuid>(
        r#"INSERT INTO support_tickets (category, subject, message, name, contact_mobile)
           VALUES ($1, $2, $3, $4, $5)
           RETURNING id"#,
    )
    .bind(payload.category.trim())
    .bind(payload.subject.trim())
    .bind(payload.message.trim())
    .bind(payload.name.trim())
    .bind(payload.contact_mobile.trim())
    .fetch_one(&state.db)
    .await;

    match ticket_id {
        Ok(id) => (
            StatusCode::CREATED,
            Json(json!({ "reference": format!("FC-SUP-{}", id.simple()) })),
        )
            .into_response(),
        Err(error) => {
            tracing::error!("Failed to create support ticket: {}", error);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Unable to submit the support request.",
                None,
            )
            .into_response()
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn valid_ticket() -> CreateSupportTicket {
        CreateSupportTicket {
            category: "account".into(),
            subject: "Cannot sign in".into(),
            message: "I cannot sign in to my account.".into(),
            name: "Farmer Name".into(),
            contact_mobile: "9876543210".into(),
        }
    }

    #[test]
    fn accepts_valid_support_ticket() {
        assert!(validate_ticket(&valid_ticket()).is_empty());
    }

    #[test]
    fn rejects_invalid_category_lengths_and_mobile() {
        let ticket = CreateSupportTicket {
            category: "other;drop".into(),
            subject: " ".into(),
            message: "short".into(),
            name: "A".into(),
            contact_mobile: "1234567890".into(),
        };
        let errors = validate_ticket(&ticket);

        assert!(errors.contains_key("category"));
        assert!(errors.contains_key("subject"));
        assert!(errors.contains_key("message"));
        assert!(errors.contains_key("name"));
        assert!(errors.contains_key("contact_mobile"));
    }

    #[test]
    fn rate_limit_is_per_ip_and_expires_after_one_hour() {
        let now = Utc::now();
        let mut buckets = HashMap::new();
        for _ in 0..RATE_LIMIT {
            assert!(allow_ticket("127.0.0.1", now, &mut buckets));
        }
        assert!(!allow_ticket("127.0.0.1", now, &mut buckets));
        assert!(allow_ticket(
            "127.0.0.1",
            now + RATE_WINDOW + Duration::seconds(1),
            &mut buckets,
        ));
        assert!(allow_ticket("127.0.0.2", now, &mut buckets));
    }
}
