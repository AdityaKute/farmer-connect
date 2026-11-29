use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use uuid::Uuid;

pub const USER_SELECT_COLS: &str = "id, name, full_name, mobile, role, status, status_reason, suspension_reason, district, taluka, village, array_to_string(crops, ', ') AS crops, land_acres::DOUBLE PRECISION AS land_acres, irrigation, onboarding_completed, created_at";

#[derive(Debug, Clone, Serialize, Deserialize, FromRow)]
pub struct User {
    pub id: Uuid,
    pub name: String,
    pub full_name: Option<String>,
    pub mobile: String,
    pub role: String,   // "FARMER" | "ADMIN"
    pub status: String, // "ACTIVE" | "SUSPENDED"
    pub status_reason: Option<String>,
    pub suspension_reason: Option<String>,
    pub district: Option<String>,
    pub taluka: Option<String>,
    pub village: Option<String>,
    pub crops: Option<String>,
    pub land_acres: Option<f64>,
    pub irrigation: Option<String>,
    pub onboarding_completed: bool,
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

#[derive(Debug, Deserialize)]
pub struct RegisterFarmer {
    pub name: String,
    pub mobile: String,
    pub district: String,
    pub taluka: String,
    pub village: Option<String>,
    pub crops: Option<String>,
    #[serde(rename = "landAcres")]
    pub land_acres: Option<f64>,
    pub irrigation: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct UpdateProfile {
    pub name: Option<String>,
    #[serde(rename = "fullName", alias = "full_name")]
    pub full_name: Option<String>,
    pub district: Option<String>,
    pub taluka: Option<String>,
    pub village: Option<String>,
    pub crops: Option<String>,
    #[serde(rename = "landAcres")]
    pub land_acres: Option<f64>,
    pub irrigation: Option<String>,
}
