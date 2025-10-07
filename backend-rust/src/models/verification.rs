use serde::{Deserialize, Serialize};
use uuid::Uuid;
use chrono::{DateTime, Utc};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Verification {
    pub id: Uuid,
    pub clip_id: Uuid,
    pub user_id: Uuid,
    pub vote: Vote,
    pub confidence: i32,
    pub comment: Option<String>,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize, sqlx::Type)]
#[sqlx(type_name = "text")]
pub enum Vote {
    #[sqlx(rename = "cheat")]
    Cheat,
    #[sqlx(rename = "legit")]
    Legit,
    #[sqlx(rename = "unsure")]
    Unsure,
}
