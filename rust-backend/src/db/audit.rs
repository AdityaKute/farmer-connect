use sqlx::PgPool;
use uuid::Uuid;

/// Appends an immutable audit entry for administrative mutations.
pub async fn record_audit(
    db: &PgPool,
    actor_id: Uuid,
    action: &str,
    target_type: &str,
    target_id: &str,
    before_state: Option<serde_json::Value>,
    after_state: Option<serde_json::Value>,
) {
    let res = sqlx::query(
        r#"INSERT INTO audit_log (actor_id, action, target_type, target_id, before_state, after_state)
           VALUES ($1, $2, $3, $4, $5, $6)"#,
    )
    .bind(actor_id)
    .bind(action)
    .bind(target_type)
    .bind(target_id)
    .bind(before_state)
    .bind(after_state)
    .execute(db)
    .await;

    if let Err(e) = res {
        tracing::error!("Failed to record audit entry ({}): {}", action, e);
    }
}
