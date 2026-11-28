use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use uuid::Uuid;
use chrono::{DateTime, Utc};

#[derive(Debug, Clone, Serialize, Deserialize, FromRow)]
pub struct User {
    pub id: Uuid,
    pub name: String,
    pub mobile: String,
    pub role: String,       // "FARMER" | "SHETSAHAKARI" | "ADMIN"
    pub status: String,     // "PENDING" | "ACTIVE" | "SUSPENDED"
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct OtpRequest {
    pub mobile: String,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct OtpVerify {
    pub mobile: String,
    pub otp: String,
}

#[derive(Debug, Serialize)]
pub struct AuthResponse {
    pub token: String,
    pub role: String,
    pub name: String,
    pub mobile: String,
}

#[derive(Debug, Deserialize)]
pub struct UpdateProfile {
    pub name: Option<String>,
}
