# Documentation Index

## Quick Access

### Getting Started
- **[START_HERE.md](START_HERE.md)** - 3-step quick start
- **[QUICKSTART.md](QUICKSTART.md)** - Detailed setup guide

### Documentation
- **[README.md](README.md)** - Complete documentation
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Deployment guide
- **[IMAGE_EDITING_GUIDE.md](IMAGE_EDITING_GUIDE.md)** - Flutter integration

### Overview
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Project summary

## API Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/jobs` | POST | Create job |
| `/api/jobs/{id}` | GET | Get job status |
| `/api/jobs` | GET | List jobs |
| `/api/health` | GET | Health check |

Full interactive docs: http://localhost:8000/docs (when running)

## Project Structure

```
app/
├── api/          # API endpoints
├── services/     # Business logic
├── models/       # Database models
├── schemas/      # Validation schemas
└── main.py       # Application entry
```

## Common Tasks

**Setup:**
```bash
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
echo "FAL_API_KEY=key" > .env
uvicorn app.main:app --reload
```

**Deploy:**
- Push to GitHub
- Deploy to Render.com
- Add `FAL_API_KEY` environment variable

---

**Need help?** Check the relevant documentation file above.
