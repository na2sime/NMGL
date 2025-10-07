# NMGL - MVP Plan

## MVP Objective
Deliver a minimal functional version that allows:
1. Upload clips with basic annotations
2. Browse a gallery of clips
3. Simple community verification system
4. Basic dataset export

**Estimated timeline**: 4-6 weeks for 1-2 developers

---

## Phase 1: Foundation (Week 1)
**Objective**: Functional base infrastructure

### Backend (Rust)
- [ ] Initialize Rust project with Axum + modular structure
- [ ] Setup SQLite + SQLx
- [ ] Create data models (User, Clip, Verification)
- [ ] Simple auth system (JWT)
- [ ] `/health` endpoint for monitoring

### Backend (Python)
- [ ] Initialize FastAPI project for ML service
- [ ] Basic analytics endpoints
- [ ] Database read-only access setup

### Frontend
- [ ] Initialize React + TypeScript + Vite project
- [ ] Setup TailwindCSS
- [ ] Basic routing (Home, Upload, Gallery, Clip Detail)
- [ ] Base UI components (Header, Footer, Button, Card)

### DevOps
- [ ] Docker Compose for dev (Rust API + Python API + frontend)
- [ ] README with setup instructions
- [ ] Git workflow (main + develop branches)

**Deliverables**:
- Compilable project, runnable locally
- Simple homepage with navigation

---

## Phase 2: Upload & Storage (Week 2)
**Objective**: Enable clip uploads with metadata

### Backend (Rust)
- [ ] Endpoint `POST /api/upload`
  - Video format validation (.mp4, .mov)
  - Size limit (< 100MB)
  - Local save to `./uploads/pending/`
- [ ] Video metadata extraction (duration, resolution) with FFmpeg
- [ ] Automatic thumbnail generation
- [ ] Endpoint `GET /api/clips` (list with pagination)
- [ ] Endpoint `GET /api/clips/{id}` (clip details)

### Frontend
- [ ] Upload page with form:
  - Video drag & drop (react-dropzone)
  - Game selection (CS:GO / Valorant)
  - Toggle "Cheat detected? (Yes/No)"
  - Optional fields: map, weapon, player
- [ ] Upload progress bar
- [ ] Success/error notifications

**Deliverables**:
- Functional upload with preview
- Clips stored in DB + filesystem

---

## Phase 3: Gallery & Viewing (Week 3)
**Objective**: Browse and filter uploaded clips

### Backend (Rust)
- [ ] Endpoint `GET /api/clips` with filters:
  - `?game=csgo|valorant`
  - `?has_cheat=true|false`
  - `?is_verified=true|false`
  - `?limit=20&offset=0` (pagination)
- [ ] Endpoint to serve static videos

### Frontend
- [ ] Gallery page:
  - Card grid with thumbnail + metadata
  - Interactive filters (dropdowns)
  - Pagination
- [ ] Clip Detail page:
  - Video player (HTML5 `<video>`)
  - Full metadata display
  - "Verified" / "Pending" badge

**Deliverables**:
- Navigable gallery with functional filters
- Smooth video playback

---

## Phase 4: Community Verification (Week 4)
**Objective**: Collaborative validation system

### Backend (Rust)
- [ ] Endpoint `POST /api/verify/{clip_id}`
  - Body: `{vote: 'cheat'|'legit'|'unsure', confidence: 1-5}`
  - One vote per user per clip (DB constraint)
- [ ] Consensus logic:
  - If ≥ 3 votes with majority (≥66%) → `is_verified = true`
  - Calculate `verification_score` based on votes
- [ ] Endpoint `GET /api/clips/pending` (unverified clips)

### Frontend
- [ ] "Verify" section for moderators:
  - Queue of pending clips
  - "Cheat" / "Legit" / "Unsure" buttons
  - Confidence slider (1-5 stars)
- [ ] Display current votes on clip detail page
- [ ] Visual badge "Community Verified"

**Deliverables**:
- Functional validation workflow
- Clips automatically verified after consensus

---

## Phase 5: Export & API (Week 5)
**Objective**: Make dataset accessible

### Backend (Python)
- [ ] Endpoint `GET /api/export`
  - Parameters: `?format=json|csv&game=csgo&verified=true`
  - Returns clip list with download URLs
- [ ] Endpoint `GET /api/stats` (dataset statistics)
  - Total clips / per game
  - Cheat/legit ratio
  - Verified vs pending clips
- [ ] API documentation with Swagger (auto-generated)

### Frontend
- [ ] "Export Dataset" page:
  - Filter selection
  - "Download JSON" / "Download CSV" button
  - Data preview
- [ ] "API Docs" page (iframe to Swagger)

**Deliverables**:
- Dataset exportable in JSON/CSV
- Documented API usable by external developers

---

## Phase 6: Polish & Launch (Week 6)
**Objective**: Finalization and public launch

### Features
- [ ] Attractive homepage with real-time stats
- [ ] Footer with GitHub, Discord, Docs links
- [ ] Role system (user / moderator / admin)
- [ ] Rate limiting on uploads (max 10/day)
- [ ] "About" page explaining the project

### Quality
- [ ] Backend unit tests (main endpoints)
- [ ] Responsive design (mobile-friendly)
- [ ] Performance optimization (lazy loading videos)
- [ ] Robust error handling

### Community
- [ ] CONTRIBUTING.md with guidelines
- [ ] GitHub issue templates
- [ ] LICENSE (MIT already present)
- [ ] Discord/forum for discussions

**Deliverables**:
- Stable and deployable version
- Complete documentation
- Active community

---

## Post-MVP (Future Roadmap)

### Short term (1-3 months)
- [ ] OAuth authentication (Google, Discord, Steam)
- [ ] User reputation system
- [ ] Advanced tags (cheat type: aimbot, wallhack, triggerbot)
- [ ] Full-text search (by player, map, description)
- [ ] Notifications (new clip, vote required)

### Medium term (3-6 months)
- [ ] AI pre-annotation integration (automatic detection)
- [ ] Dataset versioning (releases tag v1.0, v1.1...)
- [ ] Rust backend migration (partial for performance)
- [ ] S3 storage (Cloudflare R2)
- [ ] CDN for video serving
- [ ] GraphQL API complement to REST

### Long term (6-12 months)
- [ ] ML model trained on dataset
- [ ] In-game plugin (real-time detection overlay)
- [ ] Support for other games (Apex, Overwatch...)
- [ ] Bounty system for labeling
- [ ] Marketplace for trained AI models

---

## MVP Success Metrics

1. **Technical**:
   - 100+ clips uploaded in first 2 weeks
   - API response time < 200ms (p95)
   - 0 production crashes for 7 days

2. **Community**:
   - 50+ contributors who voted
   - 10+ GitHub stars in first month
   - 1+ external issue/PR

3. **Dataset**:
   - 50+ community-verified clips
   - Balanced cheat/legit ratio (40-60%)
   - Export used by ≥1 external project

---

## Risks and Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| Inappropriate content uploads | High | Moderation + report system |
| Expensive storage (heavy videos) | Medium | Size/duration limit + compression |
| Low community adoption | High | Marketing on Reddit/Discord CS:GO |
| Inconsistent annotation quality | Medium | Clear guidelines + training |
| Trolls/bots voting randomly | Medium | Captcha + reputation system |

---

## Immediate Next Steps

1. Validate this roadmap with the team
2. Setup dev environment (Docker Compose)
3. Create first GitHub issues for Phase 1
4. Start backend development (Rust models + auth)
5. Parallelize frontend development (structure + routing)
