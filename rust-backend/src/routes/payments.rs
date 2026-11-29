use axum::{
    extract::State,
    http::{HeaderMap, StatusCode},
    response::IntoResponse,
    Json,
};
use hmac::{Hmac, Mac};
use serde::Deserialize;
use serde_json::json;
use sha2::Sha256;
use sqlx::FromRow;
use std::collections::HashMap;
use std::sync::Arc;
use uuid::Uuid;

use crate::{auth::middleware::AuthUser, error::api_error, AppState};

type HmacSha256 = Hmac<Sha256>;

#[derive(Debug, Deserialize)]
pub struct CreateContributionPayload {
    pub amount: i64,
    #[serde(rename = "paymentMethod")]
    pub payment_method: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct WebhookPayload {
    #[serde(rename = "orderId")]
    pub order_id: String,
    pub status: String, // "SUCCESS" | "FAILED"
}

#[derive(Debug, FromRow, serde::Serialize)]
pub struct ReceiptRow {
    pub id: Uuid,
    pub campaign_id: Uuid,
    pub campaign_title: String,
    pub user_id: Uuid,
    pub amount: i64,
    pub payment_method: String,
    pub status: String,
    pub receipt_code: String,
    pub order_id: Option<String>,
    pub gateway: Option<String>,
    pub signature_verified: bool,
    pub created_at: chrono::DateTime<chrono::Utc>,
}

/// POST /api/campaigns/{id}/contributions (and /api/farmer/campaigns/{id}/contribute)
/// Requires PAYMENT_KEY_ID & PAYMENT_KEY_SECRET; creates an order via configured
/// gateway and rejects cleanly with 503 PAYMENT_NOT_CONFIGURED when secrets are missing.
pub async fn create_contribution(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    axum::extract::Path(campaign_id): axum::extract::Path<Uuid>,
    Json(payload): Json<CreateContributionPayload>,
) -> impl IntoResponse {
    if payload.amount < 50 {
        let mut fields = HashMap::new();
        fields.insert(
            "amount".to_string(),
            "Minimum contribution is ₹50".to_string(),
        );
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Amount must be at least ₹50",
            Some(fields),
        )
        .into_response();
    }

    let (Some(key_id), Some(key_secret)) = (
        state.config.payment_key_id.as_deref(),
        state.config.payment_key_secret.as_deref(),
    ) else {
        return api_error(
            StatusCode::SERVICE_UNAVAILABLE,
            "PAYMENT_NOT_CONFIGURED",
            "Payment gateway credentials (PAYMENT_KEY_ID, PAYMENT_KEY_SECRET) are not configured on the server.",
            None,
        )
        .into_response();
    };

    let campaign_title: Option<String> =
        sqlx::query_scalar("SELECT title FROM campaigns WHERE id = $1")
            .bind(campaign_id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    let Some(campaign_title) = campaign_title else {
        return api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Campaign not found",
            None,
        )
        .into_response();
    };

    let receipt_code = format!("FC-{}", Uuid::new_v4().to_string()[..8].to_uppercase());
    let method = payload.payment_method.unwrap_or_else(|| "UPI".to_string());

    // Create order through configured gateway (Razorpay orders endpoint).
    let gateway_res = state
        .http
        .post("https://api.razorpay.com/v1/orders")
        .basic_auth(key_id, Some(key_secret))
        .json(&json!({
            "amount": payload.amount * 100,
            "currency": "INR",
            "receipt": receipt_code,
        }))
        .send()
        .await;

    let order_id = match gateway_res {
        Ok(resp) if resp.status().is_success() => {
            let body = resp.json::<serde_json::Value>().await.unwrap_or_default();
            body["id"]
                .as_str()
                .map(|s| s.to_string())
                .unwrap_or_else(|| format!("order_{}", &Uuid::new_v4().to_string()[..10]))
        }
        Ok(resp) => {
            tracing::warn!("Payment gateway returned status {}", resp.status());
            return api_error(
                StatusCode::BAD_GATEWAY,
                "PAYMENT_GATEWAY_ERROR",
                "Payment gateway rejected order creation.",
                None,
            )
            .into_response();
        }
        Err(e) => {
            tracing::error!("Payment gateway network error: {}", e);
            return api_error(
                StatusCode::BAD_GATEWAY,
                "PAYMENT_GATEWAY_ERROR",
                "Failed to connect to configured payment gateway.",
                None,
            )
            .into_response();
        }
    };

    let _ = sqlx::query(
        r#"INSERT INTO payment_orders (order_id, campaign_id, user_id, amount, currency, gateway, status)
           VALUES ($1, $2, $3, $4, 'INR', $5, 'CREATED')"#,
    )
    .bind(&order_id)
    .bind(campaign_id)
    .bind(auth.id)
    .bind(payload.amount)
    .bind(&state.config.payment_provider)
    .execute(&state.db)
    .await;

    let inserted = sqlx::query_scalar::<_, Uuid>(
        r#"INSERT INTO contributions (campaign_id, user_id, amount, payment_method, status, receipt_code, order_id, gateway, signature_verified)
           VALUES ($1, $2, $3, $4, 'PENDING', $5, $6, $7, FALSE)
           RETURNING id"#,
    )
    .bind(campaign_id)
    .bind(auth.id)
    .bind(payload.amount)
    .bind(&method)
    .bind(&receipt_code)
    .bind(&order_id)
    .bind(&state.config.payment_provider)
    .fetch_one(&state.db)
    .await;

    match inserted {
        Ok(contribution_id) => (
            StatusCode::CREATED,
            Json(json!({
                "contributionId": contribution_id,
                "orderId": order_id,
                "keyId": key_id,
                "gateway": state.config.payment_provider,
                "amount": payload.amount,
                "currency": "INR",
                "paymentMethod": method,
                "status": "PENDING",
                "receiptCode": receipt_code,
                "campaignId": campaign_id,
                "campaignTitle": campaign_title,
                "timestamp": chrono::Utc::now().to_rfc3339(),
            })),
        )
            .into_response(),
        Err(e) => {
            tracing::error!("Failed to record contribution order: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to persist payment order",
                None,
            )
            .into_response()
        }
    }
}

/// POST /api/payments/webhook
/// Verifies HMAC-SHA256 signature (`X-Razorpay-Signature` / `X-Payment-Signature`)
/// against PAYMENT_WEBHOOK_SECRET before settling contribution status.
pub async fn payment_webhook(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    body: String,
) -> impl IntoResponse {
    let Some(secret) = state.config.payment_webhook_secret.as_deref() else {
        return api_error(
            StatusCode::SERVICE_UNAVAILABLE,
            "PAYMENT_NOT_CONFIGURED",
            "PAYMENT_WEBHOOK_SECRET is not configured",
            None,
        )
        .into_response();
    };

    let provided_sig = headers
        .get("x-razorpay-signature")
        .or_else(|| headers.get("x-payment-signature"))
        .and_then(|v| v.to_str().ok())
        .unwrap_or("");

    let mut mac = match HmacSha256::new_from_slice(secret.as_bytes()) {
        Ok(m) => m,
        Err(_) => {
            return api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Invalid secret",
                None,
            )
            .into_response();
        }
    };
    mac.update(body.as_bytes());
    let expected = hex::encode(mac.finalize().into_bytes());

    if provided_sig.is_empty() || provided_sig != expected {
        return api_error(
            StatusCode::UNAUTHORIZED,
            "INVALID_SIGNATURE",
            "Webhook signature verification failed",
            None,
        )
        .into_response();
    }

    let Ok(payload) = serde_json::from_str::<WebhookPayload>(&body) else {
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Malformed webhook payload",
            None,
        )
        .into_response();
    };

    let final_status = if payload.status.eq_ignore_ascii_case("SUCCESS") {
        "SUCCESS"
    } else {
        "FAILED"
    };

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

    let updated: Option<(Uuid, Uuid, i64)> = sqlx::query_as(
        r#"UPDATE contributions
           SET status = $1, signature_verified = TRUE
           WHERE order_id = $2 AND status = 'PENDING'
           RETURNING id, campaign_id, amount"#,
    )
    .bind(final_status)
    .bind(&payload.order_id)
    .fetch_optional(&mut *tx)
    .await
    .ok()
    .flatten();

    if let Some((_, campaign_id, amount)) = updated {
        let _ = sqlx::query(
            "UPDATE payment_orders SET status = $1, updated_at = NOW() WHERE order_id = $2",
        )
        .bind(final_status)
        .bind(&payload.order_id)
        .execute(&mut *tx)
        .await;

        if final_status == "SUCCESS" {
            let _ = sqlx::query(
                "UPDATE campaigns SET raised_amount = raised_amount + $1, contributor_count = contributor_count + 1 WHERE id = $2",
            )
            .bind(amount)
            .bind(campaign_id)
            .execute(&mut *tx)
            .await;
        }
    }

    let _ = tx.commit().await;
    (
        StatusCode::OK,
        Json(json!({ "received": true, "status": final_status })),
    )
        .into_response()
}

/// GET /api/contributions/{id}/receipt
pub async fn get_receipt(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    axum::extract::Path(id): axum::extract::Path<Uuid>,
) -> impl IntoResponse {
    let row = sqlx::query_as::<_, ReceiptRow>(
        r#"SELECT c.id, c.campaign_id, camp.title AS campaign_title, c.user_id,
                  c.amount, c.payment_method, c.status, c.receipt_code, c.order_id,
                  c.gateway, c.signature_verified, c.created_at
           FROM contributions c
           JOIN campaigns camp ON camp.id = c.campaign_id
           WHERE c.id = $1"#,
    )
    .bind(id)
    .fetch_optional(&state.db)
    .await
    .ok()
    .flatten();

    let Some(receipt) = row else {
        return api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Receipt not found",
            None,
        )
        .into_response();
    };

    if receipt.user_id != auth.id && auth.role != "ADMIN" {
        return api_error(StatusCode::FORBIDDEN, "FORBIDDEN", "Access denied", None)
            .into_response();
    }

    (StatusCode::OK, Json(json!(receipt))).into_response()
}
