use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use uuid::Uuid;

#[derive(Debug, Clone, Serialize, Deserialize, FromRow)]
pub struct Report {
    pub id: Uuid,
    pub submitted_by: Uuid,
    pub report_type: String,
    pub title: String,
    pub description: Option<String>,
    pub location: Option<String>,
    pub status: String, // "DRAFT"|"SUBMITTED"|"UNDER_REVIEW"|"APPROVED"|"REJECTED"|"PUBLISHED"
    pub minimum_price: Option<i64>,
    pub maximum_price: Option<i64>,
    pub average_price: Option<i64>,
    pub reject_reason: Option<String>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct RejectRequest {
    pub reason: String,
}
