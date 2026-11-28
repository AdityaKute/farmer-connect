use axum::{
    async_trait,
    extract::FromRequestParts,
    http::{request::Parts, StatusCode},
};
use uuid::Uuid;

use crate::{auth::jwt::verify_token, AppState};

/// Extractor that validates the `Authorization: Bearer <token>` header
/// and populates the authenticated user's id and role.
#[derive(Debug, Clone)]
pub struct AuthUser {
    pub id: Uuid,
    pub role: String,
}

#[async_trait]
impl FromRequestParts<AppState> for AuthUser {
    type Rejection = (StatusCode, axum::Json<serde_json::Value>);

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let unauthorized = || {
            (
                StatusCode::UNAUTHORIZED,
                axum::Json(serde_json::json!({ "error": "Unauthorized", "message": "Missing or invalid token" })),
            )
        };

        // Extract Authorization header
        let auth_header = parts
            .headers
            .get(axum::http::header::AUTHORIZATION)
            .and_then(|v| v.to_str().ok())
            .ok_or_else(unauthorized)?;

        // Expect "Bearer <token>"
        let token = auth_header
            .strip_prefix("Bearer ")
            .ok_or_else(unauthorized)?;

        // Verify token
        let claims = verify_token(token, &state.config.jwt_secret).map_err(|_| unauthorized())?;

        let user_id = Uuid::parse_str(&claims.sub).map_err(|_| unauthorized())?;

        Ok(AuthUser {
            id: user_id,
            role: claims.role,
        })
    }
}
