use axum::{
    extract::{Path, Query, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use serde_json::json;
use sqlx::FromRow;
use std::collections::HashMap;
use std::sync::Arc;
use uuid::Uuid;

use crate::{
    auth::middleware::AuthUser,
    error::{api_error, Paginated},
    AppState,
};

#[derive(Debug, Serialize, FromRow)]
pub struct AiConversation {
    pub id: Uuid,
    pub user_id: Uuid,
    pub title: String,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Serialize, FromRow)]
pub struct AiMessage {
    pub id: Uuid,
    pub conversation_id: Uuid,
    pub role: String,
    pub content: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct PageQuery {
    pub page: Option<i64>,
    pub page_size: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct ConversationPayload {
    pub title: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct SendMessagePayload {
    pub content: String,
}

/// GET /api/ai/conversations
pub async fn list_conversations(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Query(q): Query<PageQuery>,
) -> impl IntoResponse {
    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(20).clamp(1, 50);
    let offset = (page - 1) * page_size;

    let total: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM ai_conversations WHERE user_id = $1")
        .bind(auth.id)
        .fetch_one(&state.db)
        .await
        .unwrap_or(0);

    let items = sqlx::query_as::<_, AiConversation>(
        r#"SELECT id, user_id, title, updated_at
           FROM ai_conversations
           WHERE user_id = $1
           ORDER BY updated_at DESC
           LIMIT $2 OFFSET $3"#,
    )
    .bind(auth.id)
    .bind(page_size)
    .bind(offset)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(json!({
            "configured": state.config.ai_api_key.is_some(),
            "provider": state.config.ai_provider,
            "items": items,
            "page": page,
            "page_size": page_size,
            "total": total,
        })),
    )
}

/// POST /api/ai/conversations
pub async fn create_conversation(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Json(payload): Json<ConversationPayload>,
) -> impl IntoResponse {
    let title = payload
        .title
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| "नवीन चर्चा / New Chat".to_string());

    let res = sqlx::query_as::<_, AiConversation>(
        r#"INSERT INTO ai_conversations (user_id, title)
           VALUES ($1, $2)
           RETURNING id, user_id, title, updated_at"#,
    )
    .bind(auth.id)
    .bind(&title)
    .fetch_one(&state.db)
    .await;

    match res {
        Ok(conv) => (StatusCode::CREATED, Json(json!(conv))).into_response(),
        Err(e) => {
            tracing::error!("Failed to create conversation: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to create conversation",
                None,
            )
            .into_response()
        }
    }
}

/// PATCH /api/ai/conversations/{id}
pub async fn rename_conversation(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<ConversationPayload>,
) -> impl IntoResponse {
    let title = payload.title.unwrap_or_default().trim().to_string();
    if title.is_empty() {
        let mut fields = HashMap::new();
        fields.insert("title".to_string(), "Title is required".to_string());
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Conversation title is required",
            Some(fields),
        )
        .into_response();
    }

    let res = sqlx::query_as::<_, AiConversation>(
        r#"UPDATE ai_conversations
           SET title = $1, updated_at = NOW()
           WHERE id = $2 AND user_id = $3
           RETURNING id, user_id, title, updated_at"#,
    )
    .bind(&title)
    .bind(id)
    .bind(auth.id)
    .fetch_optional(&state.db)
    .await;

    match res {
        Ok(Some(conv)) => (StatusCode::OK, Json(json!(conv))).into_response(),
        Ok(None) => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Conversation not found",
            None,
        )
        .into_response(),
        Err(e) => {
            tracing::error!("Rename conversation failed: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to rename conversation",
                None,
            )
            .into_response()
        }
    }
}

/// DELETE /api/ai/conversations/{id}
pub async fn delete_conversation(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
) -> impl IntoResponse {
    let res = sqlx::query("DELETE FROM ai_conversations WHERE id = $1 AND user_id = $2")
        .bind(id)
        .bind(auth.id)
        .execute(&state.db)
        .await;

    match res {
        Ok(r) if r.rows_affected() == 0 => api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Conversation not found",
            None,
        )
        .into_response(),
        Ok(_) => StatusCode::NO_CONTENT.into_response(),
        Err(e) => {
            tracing::error!("Delete conversation failed: {}", e);
            api_error(
                StatusCode::INTERNAL_SERVER_ERROR,
                "INTERNAL_ERROR",
                "Failed to delete conversation",
                None,
            )
            .into_response()
        }
    }
}

/// GET /api/ai/conversations/{id}/messages
pub async fn list_messages(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Query(q): Query<PageQuery>,
) -> impl IntoResponse {
    let owns: Option<Uuid> =
        sqlx::query_scalar("SELECT id FROM ai_conversations WHERE id = $1 AND user_id = $2")
            .bind(id)
            .bind(auth.id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    if owns.is_none() {
        return api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Conversation not found",
            None,
        )
        .into_response();
    }

    let page = q.page.unwrap_or(1).max(1);
    let page_size = q.page_size.unwrap_or(50).clamp(1, 100);
    let offset = (page - 1) * page_size;

    let total: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ai_messages WHERE conversation_id = $1")
            .bind(id)
            .fetch_one(&state.db)
            .await
            .unwrap_or(0);

    let items = sqlx::query_as::<_, AiMessage>(
        r#"SELECT id, conversation_id, role, content, created_at
           FROM ai_messages
           WHERE conversation_id = $1
           ORDER BY created_at ASC
           LIMIT $2 OFFSET $3"#,
    )
    .bind(id)
    .bind(page_size)
    .bind(offset)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    (
        StatusCode::OK,
        Json(Paginated {
            items,
            page,
            page_size,
            total,
        }),
    )
        .into_response()
}

/// POST /api/ai/conversations/{id}/messages
/// Returns 503 AI_NOT_CONFIGURED when AI_API_KEY is absent; otherwise queries
/// configured AI_PROVIDER (openai | gemini) with history context.
pub async fn send_message(
    State(state): State<Arc<AppState>>,
    auth: AuthUser,
    Path(id): Path<Uuid>,
    Json(payload): Json<SendMessagePayload>,
) -> impl IntoResponse {
    let owns: Option<Uuid> =
        sqlx::query_scalar("SELECT id FROM ai_conversations WHERE id = $1 AND user_id = $2")
            .bind(id)
            .bind(auth.id)
            .fetch_optional(&state.db)
            .await
            .ok()
            .flatten();

    if owns.is_none() {
        return api_error(
            StatusCode::NOT_FOUND,
            "NOT_FOUND",
            "Conversation not found",
            None,
        )
        .into_response();
    }

    let content = payload.content.trim().to_string();
    if content.is_empty() {
        let mut fields = HashMap::new();
        fields.insert(
            "content".to_string(),
            "Message content is required".to_string(),
        );
        return api_error(
            StatusCode::BAD_REQUEST,
            "VALIDATION_ERROR",
            "Empty message",
            Some(fields),
        )
        .into_response();
    }

    let Some(api_key) = state.config.ai_api_key.as_deref() else {
        return api_error(
            StatusCode::SERVICE_UNAVAILABLE,
            "AI_NOT_CONFIGURED",
            "Farm AI provider key (AI_API_KEY) is not configured on the server.",
            None,
        )
        .into_response();
    };

    let history = sqlx::query_as::<_, AiMessage>(
        r#"SELECT id, conversation_id, role, content, created_at
           FROM ai_messages
           WHERE conversation_id = $1
           ORDER BY created_at DESC
           LIMIT 8"#,
    )
    .bind(id)
    .fetch_all(&state.db)
    .await
    .unwrap_or_default();

    let reply_text = match call_configured_provider(
        &state.http,
        &state.config.ai_provider,
        api_key,
        &history,
        &content,
    )
    .await
    {
        Ok(text) => text,
        Err(err_msg) => {
            tracing::error!("Configured AI provider failed: {}", err_msg);
            return api_error(
                StatusCode::BAD_GATEWAY,
                "AI_UPSTREAM_ERROR",
                "Configured AI service returned an error. Please try again shortly.",
                None,
            )
            .into_response();
        }
    };

    let user_msg = sqlx::query_as::<_, AiMessage>(
        r#"INSERT INTO ai_messages (conversation_id, role, content)
           VALUES ($1, 'user', $2)
           RETURNING id, conversation_id, role, content, created_at"#,
    )
    .bind(id)
    .bind(&content)
    .fetch_one(&state.db)
    .await;

    let ai_msg = sqlx::query_as::<_, AiMessage>(
        r#"INSERT INTO ai_messages (conversation_id, role, content)
           VALUES ($1, 'assistant', $2)
           RETURNING id, conversation_id, role, content, created_at"#,
    )
    .bind(id)
    .bind(&reply_text)
    .fetch_one(&state.db)
    .await;

    let _ = sqlx::query("UPDATE ai_conversations SET updated_at = NOW() WHERE id = $1")
        .bind(id)
        .execute(&state.db)
        .await;

    match (user_msg, ai_msg) {
        (Ok(u), Ok(a)) => (
            StatusCode::CREATED,
            Json(json!({
                "configured": true,
                "userMessage": u,
                "assistantMessage": a,
            })),
        )
            .into_response(),
        _ => api_error(
            StatusCode::INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "Failed to store message",
            None,
        )
        .into_response(),
    }
}

async fn call_configured_provider(
    client: &reqwest::Client,
    provider: &str,
    api_key: &str,
    history: &[AiMessage],
    prompt: &str,
) -> Result<String, String> {
    let system_prompt = "You are Farmer Connect Agronomy AI helping Maharashtra farmers. Reply concisely in Marathi or English matching the user's query language, and always advise verifying pesticide doses with local agriculture officers.";

    if provider.eq_ignore_ascii_case("gemini") {
        let mut combined = String::from(system_prompt);
        combined.push_str("\n\n");
        for msg in history.iter().rev() {
            combined.push_str(&format!("{}: {}\n", msg.role, msg.content));
        }
        combined.push_str(&format!("user: {prompt}"));

        let url = format!(
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key={}",
            api_key
        );
        let resp = client
            .post(&url)
            .json(&json!({
                "contents": [{ "parts": [{ "text": combined }] }]
            }))
            .send()
            .await
            .map_err(|e| e.to_string())?;

        if !resp.status().is_success() {
            return Err(format!("Gemini HTTP {}", resp.status()));
        }
        let body = resp
            .json::<serde_json::Value>()
            .await
            .map_err(|e| e.to_string())?;
        return body["candidates"][0]["content"]["parts"][0]["text"]
            .as_str()
            .map(|s| s.trim().to_string())
            .ok_or_else(|| "Missing Gemini text field".to_string());
    }

    // Default OpenAI-compatible chat completions endpoint
    let mut messages = vec![json!({ "role": "system", "content": system_prompt })];
    for msg in history.iter().rev() {
        messages.push(json!({ "role": msg.role, "content": msg.content }));
    }
    messages.push(json!({ "role": "user", "content": prompt }));

    let resp = client
        .post("https://api.openai.com/v1/chat/completions")
        .bearer_auth(api_key)
        .json(&json!({
            "model": "gpt-4o-mini",
            "messages": messages,
            "temperature": 0.4,
        }))
        .send()
        .await
        .map_err(|e| e.to_string())?;

    if !resp.status().is_success() {
        return Err(format!("OpenAI HTTP {}", resp.status()));
    }
    let body = resp
        .json::<serde_json::Value>()
        .await
        .map_err(|e| e.to_string())?;
    body["choices"][0]["message"]["content"]
        .as_str()
        .map(|s| s.trim().to_string())
        .ok_or_else(|| "Missing OpenAI choice content".to_string())
}
