use sqlx::postgres::PgPoolOptions;
use anyhow::Result;

pub async fn create_pool(database_url: &str) -> Result<sqlx::PgPool> {
    let pool = PgPoolOptions::new()
        .max_connections(10)
        .connect(database_url)
        .await?;
    Ok(pool)
}
