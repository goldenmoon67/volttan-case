# Quick Start Guide

Get the backend running in 5 minutes!

## Prerequisites

- Python 3.11+
- pip

## Setup

```bash
# 1. Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Create .env file
echo "FAL_API_KEY=your_api_key_here" > .env

# 4. Run
uvicorn app.main:app --reload
```

## Access Points

- **API**: http://localhost:8000
- **Docs**: http://localhost:8000/docs
- **Health**: http://localhost:8000/api/health

## Test API

### Using Browser
1. Go to http://localhost:8000/docs
2. Try `POST /api/jobs`
3. Upload image + enter prompt
4. Copy job ID and check status with `GET /api/jobs/{id}`

### Using curl
```bash
# Health check
curl http://localhost:8000/api/health

# Create job
curl -X POST http://localhost:8000/api/jobs \
  -F "image=@test.jpg" \
  -F "prompt=make the sky purple"
```

## Troubleshooting

**Port in use:**
```bash
lsof -ti:8000 | xargs kill -9  # macOS/Linux
# Or use different port: --port 8080
```

**Dependencies won't install:**
```bash
pip install --upgrade pip
pip install -r requirements.txt
```

**Module not found:**
- Ensure virtual environment is activated
- Verify you're in `backend/` directory
