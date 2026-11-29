use std::env;

/// Application configuration loaded strictly from environment variables.
/// Fails startup cleanly when critical secrets are absent in production.
#[derive(Debug, Clone)]
pub struct Config {
    pub app_env: String,
    pub database_url: String,
    pub host: String,
    pub server_port: u16,
    pub jwt_secret: String,
    pub jwt_expiry_hours: i64,
    pub otp_dev_code: String,
    pub otp_rate_limit_per_min: usize,
    pub cors_allowed_origins: Vec<String>,
    pub max_body_bytes: usize,
    pub weather_api_key: Option<String>,
    pub ai_provider: String,
    pub ai_api_key: Option<String>,
    pub payment_provider: String,
    pub payment_key_id: Option<String>,
    pub payment_key_secret: Option<String>,
    pub payment_webhook_secret: Option<String>,
}

impl Config {
    pub fn from_env() -> Result<Self, String> {
        let non_empty = |k: &str| -> Option<String> {
            env::var(k)
                .ok()
                .map(|v| v.trim().to_string())
                .filter(|v| !v.is_empty())
        };

        let app_env = non_empty("APP_ENV").unwrap_or_else(|| "development".to_string());
        let is_prod = app_env.eq_ignore_ascii_case("production");

        let database_url = match non_empty("DATABASE_URL") {
            Some(url) => url,
            None if is_prod => {
                return Err("DATABASE_URL must be set in production".to_string());
            }
            None => "postgres://farmer:farmer@localhost:5432/farmer_connect".to_string(),
        };

        let jwt_secret = match non_empty("JWT_SECRET") {
            Some(s)
                if is_prod
                    && (s.len() < 32
                        || s.contains("change-this")
                        || s.contains("replace-with")) =>
            {
                return Err(
                    "JWT_SECRET must be at least 32 characters and not a placeholder in production"
                        .to_string(),
                );
            }
            Some(s) => s,
            None if is_prod => {
                return Err("JWT_SECRET must be set in production".to_string());
            }
            None => "dev-only-jwt-secret-change-before-production-32".to_string(),
        };

        let jwt_expiry_hours = non_empty("JWT_EXPIRY_HOURS")
            .and_then(|v| v.parse::<i64>().ok())
            .or_else(|| {
                non_empty("JWT_EXPIRATION_SECONDS")
                    .and_then(|v| v.parse::<i64>().ok())
                    .map(|s| (s / 3600).max(1))
            })
            .unwrap_or(24);

        let host = non_empty("HOST").unwrap_or_else(|| "0.0.0.0".to_string());
        let server_port = non_empty("SERVER_PORT")
            .or_else(|| non_empty("PORT"))
            .and_then(|v| v.parse().ok())
            .unwrap_or(8080);

        let otp_dev_code = non_empty("OTP_DEV_CODE").unwrap_or_else(|| "123456".to_string());
        let otp_rate_limit_per_min = non_empty("OTP_RATE_LIMIT_PER_MIN")
            .and_then(|v| v.parse().ok())
            .unwrap_or(5);

        let cors_allowed_origins = non_empty("CORS_ALLOWED_ORIGINS")
            .map(|raw| {
                raw.split(',')
                    .map(|s| s.trim().to_string())
                    .filter(|s| !s.is_empty())
                    .collect::<Vec<_>>()
            })
            .unwrap_or_else(|| {
                vec![
                    "http://localhost:8443".to_string(),
                    "http://127.0.0.1:8443".to_string(),
                    "http://localhost:5173".to_string(),
                ]
            });

        let max_body_bytes = non_empty("MAX_BODY_BYTES")
            .and_then(|v| v.parse().ok())
            .unwrap_or(1_048_576);

        let weather_api_key =
            non_empty("WEATHER_API_KEY").or_else(|| non_empty("OPENWEATHER_API_KEY"));
        let ai_provider = non_empty("AI_PROVIDER").unwrap_or_else(|| "openai".to_string());
        let ai_api_key = non_empty("AI_API_KEY");
        let payment_provider =
            non_empty("PAYMENT_PROVIDER").unwrap_or_else(|| "razorpay".to_string());
        let payment_key_id = non_empty("PAYMENT_KEY_ID");
        let payment_key_secret = non_empty("PAYMENT_KEY_SECRET");
        let payment_webhook_secret = non_empty("PAYMENT_WEBHOOK_SECRET");

        Ok(Config {
            app_env,
            database_url,
            host,
            server_port,
            jwt_secret,
            jwt_expiry_hours,
            otp_dev_code,
            otp_rate_limit_per_min,
            cors_allowed_origins,
            max_body_bytes,
            weather_api_key,
            ai_provider,
            ai_api_key,
            payment_provider,
            payment_key_id,
            payment_key_secret,
            payment_webhook_secret,
        })
    }
}
