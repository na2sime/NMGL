use serde::{Deserialize, Serialize};
use uuid::Uuid;
use chrono::{DateTime, Utc};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Clip {
    pub id: Uuid,
    pub uploader_id: Uuid,
    pub filename: String,
    pub file_path: String,
    pub file_size: Option<i64>,
    pub duration: Option<f64>,
    pub thumbnail_path: Option<String>,

    // Metadata
    pub game: Game,
    pub has_cheat: bool,
    pub is_verified: bool,
    pub verification_score: i32,

    // Context
    pub map_name: Option<String>,
    pub weapon: Option<String>,
    pub player_name: Option<String>,
    pub round_number: Option<i32>,
    pub tickrate: Option<i32>,
    pub description: Option<String>,

    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize, sqlx::Type)]
#[sqlx(type_name = "text")]
pub enum Game {
    #[sqlx(rename = "csgo")]
    CsGo,
    #[sqlx(rename = "valorant")]
    Valorant,
}
