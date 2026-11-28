use axum::{
    routing::{get, post, put},
    Router,
};
use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
};
use tower_http::cors::{Any, CorsLayer};
use tower_http::trace::TraceLayer;

mod auth;
mod config;
mod db;
mod error;
mod models;
mod routes;

use config::Config;

/// Shared application state available to all handlers.
#[derive(Debug, Clone)]
pub struct AppState {
    pub db: sqlx::PgPool,
    pub config: Config,
    /// In-memory OTP store: mobile → otp_code
    pub otp_store: Arc<Mutex<HashMap<String, String>>>,
}

#[tokio::main]
async fn main() {
    // Load .env file (ignore error if not present)
    let _ = dotenvy::dotenv();

    // Initialize structured logging
    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "farmer_connect=debug,tower_http=debug".into()),
        )
        .init();

    // Load configuration from environment
    let config = Config::from_env();

    // Connect to PostgreSQL
    let db_pool = db::pool::create_pool(&config.database_url)
        .await
        .expect("Failed to connect to PostgreSQL. Is the database running?");

    tracing::info!("Database connection established");

    let shared_state = Arc::new(AppState {
        db: db_pool,
        config: config.clone(),
        otp_store: Arc::new(Mutex::new(HashMap::new())),
    });

    // CORS: allow the React dev server origin
    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    // Build the router with all API routes
    let app = Router::new()
        // Auth routes (no auth required for otp endpoints)
        .route("/api/auth/otp/request",  post(routes::auth::otp_request))
        .route("/api/auth/otp/verify",   post(routes::auth::otp_verify))
        .route("/api/auth/logout",       post(routes::auth::logout))
        .route("/api/auth/me",           get(routes::auth::me))
        // Locations (authenticated)
        .route("/api/locations",                   get(routes::locations::list_locations))
        .route("/api/locations/:id/markets",       get(routes::locations::list_markets))
        // Farmer routes
        .route("/api/farmer/dashboard",    get(routes::farmer::dashboard))
        .route("/api/farmer/updates",      get(routes::farmer::updates))
        .route("/api/farmer/market-rates", get(routes::farmer::market_rates))
        .route("/api/farmer/profile",      put(routes::farmer::update_profile))
        // Agent (Shetsahakari) routes
        .route("/api/agent/tasks",   get(routes::agent::get_tasks))
        .route("/api/agent/reports", post(routes::agent::create_report))
        .route("/api/agent/reports", get(routes::agent::get_reports))
        // Admin routes
        .route("/api/admin/dashboard",              get(routes::admin::dashboard))
        .route("/api/admin/reports",                get(routes::admin::list_reports))
        .route("/api/admin/reports/:id/approve",    post(routes::admin::approve_report))
        .route("/api/admin/reports/:id/reject",     post(routes::admin::reject_report))
        .route("/api/admin/agents/:id/approve",     post(routes::admin::approve_agent))
        .route("/api/admin/agents/:id/territory",   put(routes::admin::update_agent_territory))
        // Notifications
        .route("/api/notifications", get(routes::notifications::list_notifications))
        // Middleware
        .layer(cors)
        .layer(TraceLayer::new_for_http())
        .with_state(shared_state);

    let addr = format!("0.0.0.0:{}", config.server_port);
    tracing::info!("Farmer Connect API listening on http://{}", addr);

    let listener = tokio::net::TcpListener::bind(&addr)
        .await
        .unwrap_or_else(|e| panic!("Failed to bind to {}: {}", addr, e));

    axum::serve(listener, app)
        .await
        .expect("Server error");
}
