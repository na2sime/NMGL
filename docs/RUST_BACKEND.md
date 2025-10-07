# NMGL - Rust Backend Guide

## Rust Architecture

The Rust backend handles all performance-critical operations:
- JWT authentication
- Video upload and processing
- REST API CRUD operations
- File storage
- Rate limiting

## Project Structure

```
backend-rust/
├── Cargo.toml
├── src/
│   ├── main.rs              # Entry point
│   ├── config.rs            # Configuration (env vars)
│   ├── models/              # Database models
│   │   ├── mod.rs
│   │   ├── user.rs
│   │   ├── clip.rs
│   │   └── verification.rs
│   ├── routes/              # API endpoints
│   │   ├── mod.rs
│   │   ├── auth.rs          # /auth/* routes
│   │   ├── clips.rs         # /clips/* routes
│   │   ├── upload.rs        # /upload route
│   │   ├── verify.rs        # /verify routes
│   │   └── users.rs         # /users/* routes
│   ├── services/            # Business logic
│   │   ├── mod.rs
│   │   ├── auth_service.rs
│   │   ├── video_processor.rs
│   │   ├── storage_service.rs
│   │   └── verify_service.rs
│   ├── middleware/          # Tower middleware
│   │   ├── mod.rs
│   │   ├── auth.rs          # JWT validation
│   │   ├── rate_limit.rs
│   │   └── cors.rs
│   ├── db/                  # Database layer
│   │   ├── mod.rs
│   │   └── pool.rs          # Connection pool
│   └── error.rs             # Error handling
├── migrations/              # SQLx migrations
│   ├── 20250107_init.sql
│   └── ...
└── tests/
    ├── integration/
    └── unit/
```

## Main Dependencies (Cargo.toml)

```toml
[package]
name = "nmgl-backend"
version = "0.1.0"
edition = "2021"

[dependencies]
# Web framework
axum = { version = "0.7", features = ["multipart"] }
tokio = { version = "1", features = ["full"] }
tower = { version = "0.4", features = ["limit", "timeout"] }
tower-http = { version = "0.5", features = ["cors", "trace"] }

# Database
sqlx = { version = "0.7", features = ["runtime-tokio-native-tls", "sqlite", "postgres", "uuid", "chrono"] }

# Serialization
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"

# Authentication
jsonwebtoken = "9"
argon2 = "0.5"

# Video processing
ffmpeg-next = "6"

# AWS S3 (future)
aws-sdk-s3 = "1"
aws-config = "1"

# Utilities
uuid = { version = "1.6", features = ["serde", "v4"] }
chrono = { version = "0.4", features = ["serde"] }
dotenvy = "0.15"
tracing = "0.1"
tracing-subscriber = "0.3"

[dev-dependencies]
httpc-test = "0.1"
```

## Example: Upload Route

```rust
// src/routes/upload.rs
use axum::{
    extract::{Multipart, State},
    http::StatusCode,
    Json,
};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

use crate::services::video_processor::VideoProcessor;
use crate::services::storage_service::StorageService;
use crate::models::clip::Clip;
use crate::AppState;

#[derive(Deserialize)]
pub struct UploadMetadata {
    pub game: String,
    pub has_cheat: bool,
    pub map_name: Option<String>,
    pub weapon: Option<String>,
}

#[derive(Serialize)]
pub struct UploadResponse {
    pub clip_id: Uuid,
    pub message: String,
}

pub async fn upload_clip(
    State(state): State<AppState>,
    mut multipart: Multipart,
) -> Result<Json<UploadResponse>, StatusCode> {
    let mut video_data: Option<Vec<u8>> = None;
    let mut metadata: Option<UploadMetadata> = None;

    // Parse multipart form
    while let Some(field) = multipart.next_field().await.unwrap() {
        let name = field.name().unwrap().to_string();

        match name.as_str() {
            "video" => {
                video_data = Some(field.bytes().await.unwrap().to_vec());
            }
            "metadata" => {
                let text = field.text().await.unwrap();
                metadata = Some(serde_json::from_str(&text).unwrap());
            }
            _ => {}
        }
    }

    let video_data = video_data.ok_or(StatusCode::BAD_REQUEST)?;
    let metadata = metadata.ok_or(StatusCode::BAD_REQUEST)?;

    // Validate video
    let video_info = VideoProcessor::validate_and_extract(&video_data)
        .await
        .map_err(|_| StatusCode::UNPROCESSABLE_ENTITY)?;

    // Generate unique filename
    let clip_id = Uuid::new_v4();
    let filename = format!("{}.mp4", clip_id);

    // Store video
    let file_path = StorageService::save_pending_clip(&filename, &video_data)
        .await
        .map_err(|_| StatusCode::INTERNAL_SERVER_ERROR)?;

    // Generate thumbnail
    let thumbnail_path = VideoProcessor::generate_thumbnail(&file_path, &clip_id)
        .await
        .ok();

    // Save to database
    let clip = Clip::create(
        &state.db_pool,
        clip_id,
        filename,
        file_path,
        metadata.game,
        metadata.has_cheat,
        video_info.duration,
        thumbnail_path,
    )
    .await
    .map_err(|_| StatusCode::INTERNAL_SERVER_ERROR)?;

    Ok(Json(UploadResponse {
        clip_id: clip.id,
        message: "Upload successful".to_string(),
    }))
}
```

## Example: Video Processor Service

```rust
// src/services/video_processor.rs
use std::path::Path;
use ffmpeg_next as ffmpeg;
use uuid::Uuid;

pub struct VideoInfo {
    pub duration: f64,
    pub width: u32,
    pub height: u32,
    pub codec: String,
}

pub struct VideoProcessor;

impl VideoProcessor {
    pub async fn validate_and_extract(video_data: &[u8]) -> Result<VideoInfo, String> {
        // Check file size (max 100MB)
        if video_data.len() > 100 * 1024 * 1024 {
            return Err("Video too large".to_string());
        }

        // TODO: Use FFmpeg to extract metadata
        // For now, return mock data
        Ok(VideoInfo {
            duration: 15.0,
            width: 1920,
            height: 1080,
            codec: "h264".to_string(),
        })
    }

    pub async fn generate_thumbnail(
        video_path: &str,
        clip_id: &Uuid,
    ) -> Result<String, String> {
        let thumbnail_path = format!("./uploads/thumbnails/{}.jpg", clip_id);

        // TODO: Use FFmpeg to extract frame at 50% of video
        // ffmpeg -i input.mp4 -ss 00:00:05 -vframes 1 output.jpg

        Ok(thumbnail_path)
    }
}
```

## Example: Authentication Middleware

```rust
// src/middleware/auth.rs
use axum::{
    extract::Request,
    http::StatusCode,
    middleware::Next,
    response::Response,
};
use jsonwebtoken::{decode, DecodingKey, Validation};
use serde::{Deserialize, Serialize};

#[derive(Debug, Serialize, Deserialize)]
pub struct Claims {
    pub sub: String,  // User ID
    pub exp: usize,   // Expiration
    pub role: String, // User role
}

pub async fn auth_middleware(
    mut req: Request,
    next: Next,
) -> Result<Response, StatusCode> {
    let auth_header = req
        .headers()
        .get("Authorization")
        .and_then(|h| h.to_str().ok())
        .ok_or(StatusCode::UNAUTHORIZED)?;

    if !auth_header.starts_with("Bearer ") {
        return Err(StatusCode::UNAUTHORIZED);
    }

    let token = &auth_header[7..];

    let secret = std::env::var("JWT_SECRET").expect("JWT_SECRET must be set");
    let decoding_key = DecodingKey::from_secret(secret.as_bytes());

    let token_data = decode::<Claims>(token, &decoding_key, &Validation::default())
        .map_err(|_| StatusCode::UNAUTHORIZED)?;

    // Attach claims to request extensions
    req.extensions_mut().insert(token_data.claims);

    Ok(next.run(req).await)
}
```

## Development Commands

```bash
# Create a new project
cargo new --bin backend-rust

# Install SQLx CLI (for migrations)
cargo install sqlx-cli --no-default-features --features sqlite,postgres

# Create a migration
sqlx migrate add init

# Run migrations
sqlx migrate run

# Build
cargo build

# Run with hot reload
cargo watch -x run

# Tests
cargo test

# Linting
cargo clippy

# Format
cargo fmt
```

## Configuration (.env)

```env
DATABASE_URL=sqlite:./data/nmgl.db
JWT_SECRET=your-super-secret-key-change-in-production
UPLOAD_DIR=./uploads
MAX_UPLOAD_SIZE=104857600  # 100MB
RUST_LOG=debug
PYTHON_ML_API_URL=http://localhost:8001
```

## Rust Advantages for This Project

1. **Performance**: Ultra-fast upload and video processing
2. **Memory safety**: No buffer overflow possible
3. **Native async**: Tokio handles thousands of concurrent connections
4. **Type safety**: SQLx checks SQL queries at compile time
5. **Low-level control**: Full control over FFmpeg and file storage
6. **Production-ready**: Excellent error handling and logging

## Integration with Python ML Service

The Rust API can call the Python service via HTTP:

```rust
// src/services/ml_client.rs
use reqwest::Client;
use serde::{Deserialize, Serialize};

#[derive(Serialize)]
struct AnalyzeRequest {
    clip_id: String,
    video_url: String,
}

#[derive(Deserialize)]
struct AnalyzeResponse {
    is_suspicious: bool,
    confidence: f32,
    detected_behaviors: Vec<String>,
}

pub async fn analyze_clip(clip_id: &str, video_url: &str) -> Result<AnalyzeResponse, Box<dyn std::error::Error>> {
    let client = Client::new();
    let ml_api_url = std::env::var("PYTHON_ML_API_URL")?;

    let response = client
        .post(format!("{}/ml/analyze", ml_api_url))
        .json(&AnalyzeRequest {
            clip_id: clip_id.to_string(),
            video_url: video_url.to_string(),
        })
        .send()
        .await?
        .json::<AnalyzeResponse>()
        .await?;

    Ok(response)
}
```

## Next Steps

1. Initialize Cargo project
2. Setup SQLx with SQLite
3. Create base models (User, Clip)
4. Implement `/upload` endpoint
5. FFmpeg integration for thumbnails
6. Integration tests
