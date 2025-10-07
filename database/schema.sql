-- NMGL Database Schema (SQLite)
-- This schema is for local development. PostgreSQL version will have minor differences.

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,  -- UUID as TEXT in SQLite
    username TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    hashed_password TEXT NOT NULL,
    role TEXT NOT NULL CHECK(role IN ('user', 'moderator', 'admin')),
    is_active BOOLEAN NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Clips table
CREATE TABLE IF NOT EXISTS clips (
    id TEXT PRIMARY KEY,  -- UUID as TEXT
    uploader_id TEXT NOT NULL,
    filename TEXT NOT NULL,
    file_path TEXT NOT NULL,
    file_size INTEGER,
    duration REAL,
    thumbnail_path TEXT,

    -- Metadata
    game TEXT NOT NULL CHECK(game IN ('csgo', 'valorant')),
    has_cheat BOOLEAN NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT 0,
    verification_score INTEGER NOT NULL DEFAULT 0,

    -- Context
    map_name TEXT,
    weapon TEXT,
    player_name TEXT,
    round_number INTEGER,
    tickrate INTEGER,
    description TEXT,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (uploader_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Verifications table
CREATE TABLE IF NOT EXISTS verifications (
    id TEXT PRIMARY KEY,  -- UUID as TEXT
    clip_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    vote TEXT NOT NULL CHECK(vote IN ('cheat', 'legit', 'unsure')),
    confidence INTEGER NOT NULL CHECK(confidence BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (clip_id) REFERENCES clips(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(clip_id, user_id)  -- One vote per user per clip
);

-- Tags table (for flexible metadata)
CREATE TABLE IF NOT EXISTS tags (
    id TEXT PRIMARY KEY,  -- UUID as TEXT
    clip_id TEXT NOT NULL,
    key TEXT NOT NULL,
    value TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (clip_id) REFERENCES clips(id) ON DELETE CASCADE
);

-- Export snapshots table (for tracking dataset versions)
CREATE TABLE IF NOT EXISTS export_snapshots (
    id TEXT PRIMARY KEY,  -- UUID as TEXT
    version TEXT NOT NULL,
    total_clips INTEGER NOT NULL,
    verified_clips INTEGER NOT NULL,
    file_path TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_clips_uploader ON clips(uploader_id);
CREATE INDEX IF NOT EXISTS idx_clips_game ON clips(game);
CREATE INDEX IF NOT EXISTS idx_clips_verified ON clips(is_verified);
CREATE INDEX IF NOT EXISTS idx_clips_created ON clips(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_verifications_clip ON verifications(clip_id);
CREATE INDEX IF NOT EXISTS idx_verifications_user ON verifications(user_id);
CREATE INDEX IF NOT EXISTS idx_tags_clip ON tags(clip_id);

-- Trigger to update updated_at on clips
CREATE TRIGGER IF NOT EXISTS update_clips_timestamp
AFTER UPDATE ON clips
BEGIN
    UPDATE clips SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;
