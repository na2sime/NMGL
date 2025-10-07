# NMGL - Technical Architecture

## Overview

NMGL is an open-source collaborative platform to build a cheat detection dataset for FPS games (CS:GO, Valorant).

```
┌─────────────────────────────────────────────────────────────┐
│                           USERS                              │
│              (Players, Moderators, Researchers)              │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    FRONTEND (React + TS)                     │
│  ┌─────────────┬──────────────┬─────────────┬─────────────┐│
│  │   Upload    │   Gallery    │   Verify    │  Analytics  ││
│  │   Page      │   Browser    │   Queue     │  Dashboard  ││
│  └─────────────┴──────────────┴─────────────┴─────────────┘│
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ REST API (JSON)
                         │
        ┌────────────────┴────────────────┐
        ▼                                 ▼
┌──────────────────────┐      ┌──────────────────────────┐
│  RUST API :8000      │      │  PYTHON ML API :8001     │
│  (Core Service)      │◄────►│  (Analytics & ML)        │
├──────────────────────┤      ├──────────────────────────┤
│ Routes:              │      │ Routes:                  │
│ • /auth/*            │      │ • /ml/analyze            │
│ • /clips/* (CRUD)    │      │ • /ml/annotate           │
│ • /upload            │      │ • /export/dataset        │
│ • /verify            │      │ • /stats/advanced        │
│ • /users/*           │      │ • /train/model           │
│                      │      │                          │
│ Services:            │      │ Services:                │
│ • VideoProcessor     │      │ • CheatDetector (AI)     │
│ • StorageService     │      │ • DatasetExporter        │
│ • AuthService (JWT)  │      │ • StatisticsEngine       │
│ • VerifyService      │      │ • ModelTrainer           │
└──────────┬───────────┘      └────────┬─────────────────┘
           │                           │
           └───────────┬───────────────┘
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                DATABASE (SQLite dev / PostgreSQL prod)       │
│  Tables:                                                     │
│  • users - User accounts & roles                            │
│  • clips - Video metadata & annotations                     │
│  • verifications - Community votes                          │
│  • tags - Game-specific metadata (weapon, map, etc.)        │
│  • export_snapshots - Dataset version tracking              │
└─────────────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│             STORAGE (Local dev / S3-compatible prod)         │
│  • /uploads/pending/ - Clips awaiting validation            │
│  • /clips/verified/ - Official dataset                      │
│  • /thumbnails/ - Generated previews                        │
└─────────────────────────────────────────────────────────────┘
```

## Tech Stack

### Frontend
- **React 18** + **TypeScript** - Modern user interface
- **Vite** - Fast build tool
- **TailwindCSS** - Utility-first styling
- **React Query** - State management & data fetching
- **React Router** - Navigation
- **Axios** - HTTP client
- **React Dropzone** - File upload

### Backend (Hybrid Rust + Python)

#### Rust API (Core Service) - Port 8000
- **Axum** - Ergonomic and performant web framework
- **Tokio** - Async runtime
- **SQLx** - Async SQL driver with compile-time checking
- **Serde** - JSON serialization
- **Tower** - Middleware (CORS, rate limiting, logging)
- **jsonwebtoken** - JWT authentication
- **argon2** - Secure password hashing
- **FFmpeg-next** - Video processing (thumbnails, metadata)
- **AWS SDK / S3** - Storage (local dev + prod S3)

**Rust Responsibilities**:
- Main REST API (CRUD clips, users, verifications)
- Multipart file upload
- Video processing (metadata extraction, thumbnails)
- Authentication & authorization
- File storage (local/S3)
- Rate limiting & security

#### Python Service (ML & Analytics) - Port 8001
- **FastAPI** - REST API for ML
- **PyTorch / TensorFlow** - AI models (future)
- **Pandas** - Data manipulation
- **Scikit-learn** - Basic ML (clustering, stats)
- **OpenCV / Pillow** - Advanced image processing

**Python Responsibilities**:
- Automatic pre-annotation (AI future)
- Dataset export (JSON/CSV with advanced stats)
- Suspicious behavior analysis
- Analytics dashboard
- Model training scripts

### Database
- **SQLite** - Local development (single file, easy)
- **PostgreSQL** - Production (scalable, robust)

### Storage
- **Local filesystem** - Development
- **S3-compatible** (R2, MinIO) - Production

### DevOps
- **Docker + Docker Compose** - Containerization
- **GitHub Actions** - CI/CD
- **Pre-commit hooks** - Code quality

## Data Model

### Table: users
```sql
id              UUID PRIMARY KEY
username        VARCHAR(50) UNIQUE NOT NULL
email           VARCHAR(255) UNIQUE NOT NULL
hashed_password VARCHAR(255)
role            ENUM('user', 'moderator', 'admin')
created_at      TIMESTAMP
is_active       BOOLEAN DEFAULT true
```

### Table: clips
```sql
id              UUID PRIMARY KEY
uploader_id     UUID REFERENCES users(id)
filename        VARCHAR(255) NOT NULL
file_path       VARCHAR(512) NOT NULL
file_size       INTEGER
duration        FLOAT
thumbnail_path  VARCHAR(512)

-- Metadata
game            ENUM('csgo', 'valorant') NOT NULL
has_cheat       BOOLEAN NOT NULL (uploader annotation)
is_verified     BOOLEAN DEFAULT false
verification_score INTEGER DEFAULT 0

-- Context
map_name        VARCHAR(100)
weapon          VARCHAR(100)
player_name     VARCHAR(100)
round_number    INTEGER
tickrate        INTEGER
description     TEXT

created_at      TIMESTAMP
updated_at      TIMESTAMP
```

### Table: verifications
```sql
id              UUID PRIMARY KEY
clip_id         UUID REFERENCES clips(id)
user_id         UUID REFERENCES users(id)
vote            ENUM('cheat', 'legit', 'unsure') NOT NULL
confidence      INTEGER (1-5)
comment         TEXT
created_at      TIMESTAMP

UNIQUE(clip_id, user_id)  -- One vote per user per clip
```

### Table: tags
```sql
id              UUID PRIMARY KEY
clip_id         UUID REFERENCES clips(id)
key             VARCHAR(50) NOT NULL
value           VARCHAR(255) NOT NULL
created_at      TIMESTAMP
```

## Data Flow

### 1. Clip Upload
```
User → Frontend → POST /api/upload
                   ↓
              Backend validates:
              - Video format (.mp4, .mov, .avi)
              - Size < 100MB
              - Duration < 2min
                   ↓
              Temporary storage
                   ↓
              Extract metadata:
              - Thumbnail (FFmpeg)
              - Duration, resolution
                   ↓
              Create DB entry (is_verified=false)
                   ↓
              Return clip_id → Frontend
```

### 2. Community Verification
```
Moderator → Frontend → GET /api/clips?status=pending
                        ↓
                   List of unverified clips
                        ↓
           POST /api/verify/{clip_id}
           Body: {vote: 'cheat', confidence: 4}
                        ↓
           Backend records the vote
                        ↓
           If >= 3 votes with consensus:
           → is_verified = true
           → Move to official dataset
```

### 3. Dataset Export
```
Researcher → GET /api/export?format=json&game=csgo&verified=true
              ↓
         Backend generates:
         - Filtered clip list
         - Complete metadata
         - Download URLs
              ↓
         Return JSON/CSV
```

## Security

1. **Authentication**: JWT tokens with refresh
2. **Rate limiting**: Max 10 uploads/day per user
3. **Validation**: MIME type + extension verification
4. **Sanitization**: No code execution in uploads
5. **CORS**: Strict API configuration
6. **Moderation**: Validation queue before publication

## Future Scalability

1. **CDN**: Serve videos via CloudFlare
2. **Background jobs**: Celery for async video processing
3. **Caching**: Redis for frequent metadata
4. **Sharding**: DB partitioning by game/date
5. **ML Pipeline**: AI model integration for pre-annotation

## Environments

### Development
```
Frontend: localhost:5173
Rust API: localhost:8000
Python ML API: localhost:8001
Database: SQLite (./data/nmgl.db)
Storage: ./uploads/
```

### Production
```
Frontend: nmgl.gg
Rust API: api.nmgl.gg
Python ML API: ml.nmgl.gg
Database: PostgreSQL (managed)
Storage: S3-compatible (Cloudflare R2)
```

## Inter-Service Communication

The Rust service can call the Python service for:
- Request pre-annotation of an uploaded clip
- Retrieve advanced statistics
- Trigger dataset export

The Python service accesses the DB via the Rust API (BFF pattern - Backend For Frontend) or directly in read-only mode.
