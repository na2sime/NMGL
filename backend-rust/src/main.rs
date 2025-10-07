use axum::{
    routing::{get, post},
    Router,
    Json,
};
use serde::{Deserialize, Serialize};
use std::net::SocketAddr;
use tower_http::cors::{CorsLayer, Any};
use tracing_subscriber;

mod models;
mod routes;
mod services;
mod middleware;
mod db;
mod config;
mod error;

#[derive(Clone)]
pub struct AppState {
    // Will hold DB pool and config later
}

#[derive(Serialize)]
struct HealthResponse {
    status: String,
    version: String,
}

async fn health_check() -> Json<HealthResponse> {
    Json(HealthResponse {
        status: "healthy".to_string(),
        version: env!("CARGO_PKG_VERSION").to_string(),
    })
}

#[tokio::main]
async fn main() {
    // Initialize tracing
    tracing_subscriber::fmt::init();

    // Build application state
    let state = AppState {};

    // Build router
    let app = Router::new()
        .route("/health", get(health_check))
        // Future routes will be added here
        // .nest("/api/auth", routes::auth::router())
        // .nest("/api/clips", routes::clips::router())
        // .nest("/api/upload", routes::upload::router())
        .layer(CorsLayer::permissive())
        .with_state(state);

    // Run server
    let addr = SocketAddr::from(([127, 0, 0, 1], 8000));
    tracing::info!("🚀 NMGL Rust API listening on {}", addr);

    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}
