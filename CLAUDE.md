# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**NMGL (No More Gamers Lie)** - An open-source collaborative platform to build a cheat detection dataset for FPS games (CS:GO, Valorant). The goal is to create the world's first open dataset of verified cheat clips to train AI models for automatic cheat detection.

## Architecture

- **Frontend**: React 18 + TypeScript + Vite + TailwindCSS (port 5173)
- **Rust Backend**: Axum + SQLx + Tokio (port 8000) - handles uploads, auth, video processing
- **Python Backend**: FastAPI (port 8001) - handles ML/AI, analytics, dataset export
- **Database**: SQLite (dev) / PostgreSQL (prod)
- **Storage**: Local filesystem (dev) / S3-compatible (prod)

See [ARCHITECTURE.md](./ARCHITECTURE.md) for detailed technical design.

## Development Commands

### Rust Backend (backend-rust/)
```bash
cargo build              # Build
cargo run                # Run server
cargo test               # Run tests
cargo clippy             # Lint
sqlx migrate run         # Run database migrations
```

### Python Backend (backend-python/)
```bash
pip install -r requirements.txt  # Install dependencies
uvicorn app.main:app --reload    # Run server
pytest                           # Run tests
```

### Frontend (frontend/)
```bash
npm install              # Install dependencies
npm run dev              # Dev server
npm run build            # Production build
npm run lint             # Lint
```

### Docker
```bash
docker-compose up -d     # Start all services
docker-compose logs -f   # View logs
docker-compose down      # Stop all services
```

## Project Structure

```
NMGL/
├── backend-rust/        # Rust API (core service)
│   ├── src/
│   │   ├── models/      # Database models
│   │   ├── routes/      # API endpoints
│   │   ├── services/    # Business logic
│   │   └── middleware/  # Auth, CORS, rate limiting
│   └── migrations/      # SQLx migrations
├── backend-python/      # Python ML API
│   ├── app/
│   │   ├── ml/          # ML models and inference
│   │   ├── analytics/   # Statistics and exports
│   │   └── routes/      # API endpoints
├── frontend/            # React frontend
│   ├── src/
│   │   ├── components/  # UI components
│   │   ├── pages/       # Page components
│   │   ├── hooks/       # Custom hooks
│   │   └── api/         # API client
└── database/            # Database schemas and migrations
```

## Key Features

1. **Upload System**: Users upload gameplay clips with metadata (game, suspected cheat, map, weapon)
2. **Community Verification**: Collaborative voting system to verify clips (cheat/legit/unsure)
3. **Gallery**: Browse and filter clips by game, verification status, metadata
4. **Dataset Export**: Public API to export verified clips in JSON/CSV format
5. **Analytics**: Statistics dashboard (Python service)

## Database Schema

- `users` - User accounts and roles (user/moderator/admin)
- `clips` - Video metadata, annotations, verification status
- `verifications` - Community votes (one per user per clip)
- `tags` - Game-specific metadata (weapon, map, etc.)

## Development Notes

- **SQLite for local dev**: Database stored in `./data/nmgl.db`
- **Video storage**: Local uploads in `./uploads/` directory
- **FFmpeg required**: For video thumbnail generation and metadata extraction
- **JWT auth**: JWT tokens for authentication between services
- **Rate limiting**: Max 10 uploads/day per user (configurable)

## Testing

- Rust: Unit tests for services, integration tests for API endpoints
- Python: Pytest for ML pipelines and analytics
- Frontend: Vitest for components, Playwright for E2E

## License

MIT License - See [LICENSE](./LICENSE) for details.