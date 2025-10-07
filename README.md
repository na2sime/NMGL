# NMGL - No More Gamers Lie 🎮

**Remove the cheaters from competitive FPS games.**

NMGL is an open-source collaborative platform where gamers can upload and annotate gameplay clips from CS:GO and Valorant to build the world's first open dataset of detected cheats. This dataset will be used to train AI models capable of automatically detecting cheating behavior in competitive FPS games.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Status](https://img.shields.io/badge/status-MVP%20Development-yellow.svg)
![Contributions](https://img.shields.io/badge/contributions-welcome-brightgreen.svg)

---

## 🎯 Mission

Create a free, open-source dataset of verified cheat clips to:
- Enable researchers to train anti-cheat AI models
- Democratize access to cheat detection technology
- Build a community-driven approach to fair gaming

---

## ✨ Features

### Current (MVP)
- 📤 **Upload clips** - Submit gameplay videos with annotations
- 🔍 **Browse gallery** - Filter clips by game, cheat status, verification
- ✅ **Community verification** - Collaborative voting system
- 📊 **Dataset export** - Download verified clips in JSON/CSV format
- 🔐 **Authentication** - Secure user accounts and roles

### Planned
- 🤖 AI pre-annotation of suspicious behavior
- 🏷️ Advanced tagging (aimbot, wallhack, triggerbot types)
- 🔗 OAuth login (Steam, Discord, Google)
- 📈 User reputation system
- 🌐 GraphQL API
- 🎮 Support for more games (Apex, Overwatch...)

---

## 🏗️ Architecture

```
NMGL/
├── frontend/          # React + TypeScript + Tailwind
├── backend/           # Python FastAPI
├── database/          # SQLite (dev) / PostgreSQL (prod)
├── docs/              # Documentation & guides
└── docker-compose.yml # Development environment
```

**Tech Stack**:
- **Frontend**: React 18, TypeScript, Vite, TailwindCSS
- **Backend**: Python 3.11+, FastAPI, SQLAlchemy
- **Database**: SQLite (local dev), PostgreSQL (production)
- **Storage**: Local filesystem (dev), S3-compatible (prod)

See [ARCHITECTURE.md](./ARCHITECTURE.md) for detailed technical overview.

---

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Python 3.11+
- FFmpeg (for video processing)
- Git

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/na2sime/NMGL.git
cd NMGL
```

2. **Backend setup**
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
alembic upgrade head
uvicorn app.main:app --reload
```

3. **Frontend setup**
```bash
cd frontend
npm install
npm run dev
```

4. **Access the app**
- Frontend: http://localhost:5173
- Backend API: http://localhost:8000
- API Docs: http://localhost:8000/docs

### Using Docker (Recommended)
```bash
docker-compose up -d
```

---

## 📖 Documentation

- [Architecture Overview](./ARCHITECTURE.md) - Technical design & diagrams
- [MVP Plan](./MVP_PLAN.md) - Development roadmap
- [Contributing Guide](./CONTRIBUTING.md) - How to contribute
- [API Documentation](http://localhost:8000/docs) - Interactive API docs (when running)
- [Database Schema](./database/schema.sql) - Database structure

---

## 🤝 Contributing

We welcome contributions! This is a community-driven project.

**Ways to contribute**:
- 🐛 Report bugs via [GitHub Issues](https://github.com/na2sime/NMGL/issues)
- 💡 Suggest features or improvements
- 🎥 Upload and verify clips
- 💻 Submit pull requests
- 📚 Improve documentation
- 🌍 Translate the interface

See [CONTRIBUTING.md](./CONTRIBUTING.md) for detailed guidelines.

---

## 📊 Dataset Usage

### Export Format (JSON)
```json
{
  "version": "1.0",
  "generated_at": "2025-01-15T10:30:00Z",
  "clips": [
    {
      "id": "uuid-here",
      "game": "csgo",
      "has_cheat": true,
      "is_verified": true,
      "verification_score": 4.2,
      "metadata": {
        "map": "de_dust2",
        "weapon": "AK-47",
        "duration": 12.5
      },
      "download_url": "https://dataset.nmgl.gg/clips/uuid.mp4"
    }
  ]
}
```

### API Access
```bash
# Get all verified clips
curl https://api.nmgl.gg/clips?verified=true

# Export dataset
curl https://api.nmgl.gg/export?format=json&game=csgo
```

See [API docs](http://localhost:8000/docs) for full reference.

---

## 🛣️ Roadmap

- [x] Project architecture
- [x] MVP plan
- [ ] Phase 1: Foundation (Week 1)
- [ ] Phase 2: Upload & Storage (Week 2)
- [ ] Phase 3: Gallery & Viewing (Week 3)
- [ ] Phase 4: Community Verification (Week 4)
- [ ] Phase 5: Export & API (Week 5)
- [ ] Phase 6: Polish & Launch (Week 6)
- [ ] Post-MVP: AI integration, advanced features

See [MVP_PLAN.md](./MVP_PLAN.md) for detailed timeline.

---

## 📜 License

This project is licensed under the **MIT License** - see [LICENSE](./LICENSE) file for details.

**TL;DR**: You can use, modify, and distribute this software freely. We only ask that you credit the original project.

---

## 🌟 Support the Project

- ⭐ Star this repository
- 🐦 Share on social media
- 🎮 Join our community (Discord coming soon)
- 💰 Sponsor development (GitHub Sponsors coming soon)

---

## 📧 Contact

- **GitHub**: [@na2sime](https://github.com/na2sime)
- **Issues**: [Report a bug](https://github.com/na2sime/NMGL/issues)
- **Discussions**: [Community forum](https://github.com/na2sime/NMGL/discussions)

---

## 🙏 Acknowledgments

Built with ❤️ by the gaming community, for the gaming community.

Special thanks to:
- All contributors and beta testers
- Open-source tools that made this possible
- The anti-cheat research community

**Together, we can make competitive gaming fair again.** 🎯
