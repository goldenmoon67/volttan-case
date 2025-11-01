# AI Image Editor Backend

Production-ready FastAPI backend for AI-powered image editing using fal.ai.

## Features

- **Image Upload & Processing**: Handle image uploads with validation
- **AI Image Editing**: Integration with fal.ai's nano-banana/edit model (true image-to-image editing)
- **Async Job Processing**: Background task processing with status tracking
- **Job Management**: Create, retrieve, list jobs
- **Database Persistence**: SQLite database for job history
- **RESTful API**: Well-structured endpoints with OpenAPI documentation
- **Static File Serving**: Uploaded images accessible via `/uploads/`
- **CORS Support**: Configured for cross-origin requests

## Quick Start

### Setup

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
echo "FAL_API_KEY=your_api_key_here" > .env
```

### Run

```bash
uvicorn app.main:app --reload
```

Access:
- API: http://localhost:8000
- Interactive docs: http://localhost:8000/docs

## API Endpoints

### Create Job
```http
POST /api/jobs
Content-Type: multipart/form-data

Body:
- image: file (required)
- prompt: string (required)
```

### Get Job Status
```http
GET /api/jobs/{job_id}
```

### List Jobs
```http
GET /api/jobs?page=1&page_size=50
```

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `FAL_API_KEY` | fal.ai API key | ✅ |
| `DATABASE_URL` | Database connection URL | ❌ |
| `ALLOWED_ORIGINS` | CORS origins (comma-separated) | ❌ |

## Architecture

```
Flutter Frontend → FastAPI Backend → fal.ai API
                         ↓
                    SQLite Database
```

**Layered Architecture:**
- `app/api/` - API endpoints
- `app/services/` - Business logic (fal.ai integration, image processing)
- `app/models/` - Database models
- `app/schemas/` - Request/response validation

## fal.ai Integration

**Model:** `fal-ai/nano-banana/edit`

**Features:**
- True image-to-image editing
- Synchronous endpoint (direct results, no polling)
- Base64 image encoding
- Prompt-guided editing

See [IMAGE_EDITING_GUIDE.md](IMAGE_EDITING_GUIDE.md) for Flutter integration details.

## Deployment

Deploy to Render.com:

1. Push code to GitHub
2. Create new Web Service on Render.com
3. Add `FAL_API_KEY` environment variable
4. Deploy automatically

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

## Documentation

- [QUICKSTART.md](QUICKSTART.md) - 5-minute setup guide
- [ARCHITECTURE.md](ARCHITECTURE.md) - System design
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deployment guide
- [IMAGE_EDITING_GUIDE.md](IMAGE_EDITING_GUIDE.md) - Flutter integration

## Tech Stack

- **FastAPI** - Web framework
- **SQLAlchemy** - ORM
- **SQLite** - Database
- **httpx** - Async HTTP client
- **Pillow** - Image processing

---

**Built with FastAPI, fal.ai, and modern Python best practices**
