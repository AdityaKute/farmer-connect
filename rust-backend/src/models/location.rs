use serde::{Deserialize, Serialize};
use sqlx::FromRow;

#[allow(dead_code)]
#[derive(Debug, Serialize, Deserialize, FromRow)]
pub struct Location {
    pub id: i64,
    pub state: String,
    pub district: String,
    pub taluka: String,
    pub level: String,
}

#[allow(dead_code)]
#[derive(Debug, Serialize, Deserialize, FromRow)]
pub struct Market {
    pub id: i64,
    pub name: String,
    pub location_id: i64,
    pub distance_km: Option<f64>,
}
