use axum::{
    async_trait,
    extract::FromRequestParts,
    http::{request::Parts, StatusCode},
};
use std::sync::Arc;
use uuid::Uuid;

use crate::{auth::jwt::verify_token, error::api_error, AppState};

/// Extractor that validates `Authorization: Bearer <token>` and ensures the role
/// is an active supported role (`FARMER` or `ADMIN`).
#[derive(Debug, Clone)]
pub struct AuthUser {
    pub id: Uuid,
    pub role: String,
}

#[async_trait]
impl FromRequestParts<Arc<AppState>> for AuthUser {
    type Rejection = (StatusCode, axum::Json<serde_json::Value>);

    async fn from_request_parts(
        parts: &mut Parts,
        state: &Arc<AppState>,
    ) -> Result<Self, Self::Rejection> {
        let unauthorized = || {
            api_error(
                StatusCode::UNAUTHORIZED,
                "UNAUTHORIZED",
                "Missing or invalid authentication token",
                None,
            )
        };

        let auth_header = parts
            .headers
            .get(axum::http::header::AUTHORIZATION)
            .and_then(|v| v.to_str().ok())
            .ok_or_else(unauthorized)?;

        let token = auth_header
            .strip_prefix("Bearer ")
            .ok_or_else(unauthorized)?;

        let claims = verify_token(token, &state.config.jwt_secret).map_err(|_| unauthorized())?;
        if claims.role != "FARMER" && claims.role != "ADMIN" {
            return Err(api_error(
                StatusCode::FORBIDDEN,
                "ROLE_REMOVED",
                "role removed: this account type is no longer supported",
                None,
            ));
        }

        let user_id = Uuid::parse_str(&claims.sub).map_err(|_| unauthorized())?;

        Ok(AuthUser {
            id: user_id,
            role: claims.role,
        })
    }
}
