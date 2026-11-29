use farmer_connect::{build_router, db, AppState, Config};
use std::collections::HashMap;
use std::net::SocketAddr;
use std::sync::{Arc, Mutex};

#[tokio::main]
async fn main() {
    dotenvy::dotenv().ok();

    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "farmer_connect=info,tower_http=info".into()),
        )
        .init();

    let config = Config::from_env().unwrap_or_else(|e| {
        eprintln!("Configuration error: {e}");
        std::process::exit(1);
    });

    tracing::info!("Connecting to PostgreSQL...");
    let db_pool = db::pool::create_pool(&config.database_url)
        .await
        .expect("Failed to connect to PostgreSQL. Is the database running?");
    tracing::info!("Database connection established");

    let shared_state = Arc::new(AppState {
        db: db_pool,
        config: config.clone(),
        otp_store: Arc::new(Mutex::new(HashMap::new())),
        rate_limits: Arc::new(Mutex::new(HashMap::new())),
        http: reqwest::Client::builder()
            .timeout(std::time::Duration::from_secs(15))
            .build()
            .expect("HTTP client init failed"),
    });

    let app = build_router(shared_state);
    let addr = format!("{}:{}", config.host, config.server_port);
    tracing::info!("Farmer Connect API listening on http://{}", addr);

    let listener = tokio::net::TcpListener::bind(&addr)
        .await
        .unwrap_or_else(|e| panic!("Failed to bind to {addr}: {e}"));

    axum::serve(
        listener,
        app.into_make_service_with_connect_info::<SocketAddr>(),
    )
    .await
    .expect("Server encountered a fatal error");
}
