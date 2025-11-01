# START HERE

## Quick Start (3 Steps)

### 1. Setup
```bash
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Configure
Create `.env` file:
```
FAL_API_KEY=your_api_key_here
```

### 3. Run
```bash
uvicorn app.main:app --reload
```

**Done!** 🎉 API at http://localhost:8000

## Documentation

- **[QUICKSTART.md](QUICKSTART.md)** - Detailed setup
- **[README.md](README.md)** - Full documentation
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Deploy to production
- **[IMAGE_EDITING_GUIDE.md](IMAGE_EDITING_GUIDE.md)** - Flutter integration

## Quick Test

1. Visit http://localhost:8000/docs
2. Try `POST /api/jobs` with image + prompt
3. Use `GET /api/jobs/{id}` to check status

## Features

✅ Image upload & validation  
✅ AI image editing via fal.ai  
✅ Job status tracking  
✅ Database persistence  
✅ Static file serving  

---

**Ready to start?** Follow [QUICKSTART.md](QUICKSTART.md)
