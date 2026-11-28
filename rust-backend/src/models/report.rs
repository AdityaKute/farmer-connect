use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use uuid::Uuid;
use chrono::{DateTime, Utc};

#[derive(Debug, Clone, Serialize, Deserialize, FromRow)]
pub struct Report {
    pub id: Uuid,
    pub agent_id: Uuid,
    pub report_type: String,
    pub title: String,
    pub description: String,
    pub location: String,
    pub status: String,     // "DRAFT"|"SUBMITTED"|"UNDER_REVIEW"|"APPROVED"|"REJECTED"|"PUBLISHED"
    pub minimum_price: Option<i64>,
    pub maximum_price: Option<i64>,
    pub average_price: Option<i64>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct CreateReport {
    pub report_type: String,
    pub title: String,
    pub description: String,
    pub location: String,
    #[serde(rename = "minimumPrice")]
    pub minimum_price: Option<i64>,
    #[serde(rename = "maximumPrice")]
    pub maximum_price: Option<i64>,
    #[serde(rename = "averagePrice")]
    pub average_price: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct RejectRequest {
    pub reason: String,
}
