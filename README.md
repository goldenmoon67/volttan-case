# Voltran - AI Image Editor

AI-powered image editing application with a Flutter Web frontend and FastAPI backend.

## 🏗️ Project Structure

```
voltran/
├── backend/     # FastAPI backend (Python)
└── frontend/    # Flutter Web application
```

## 🚀 Quick Start

### Backend Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Create .env file
echo "FAL_API_KEY=your_api_key_here" > .env

# Run server
uvicorn app.main:app --reload
```

Backend runs on: `http://localhost:8000`

### Frontend Setup

```bash
cd frontend
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Create .env file (set BASE_URL=http://localhost:8000)
cp .env.example .env

# Run app
flutter run -d chrome
```

## 📚 Documentation

- **Backend**: See [backend/README.md](backend/README.md) for detailed API documentation
- **Frontend**: See [frontend/README.md](frontend/README.md) for Flutter setup and architecture

## 🛠️ Tech Stack

- **Backend**: FastAPI, SQLAlchemy, fal.ai
- **Frontend**: Flutter Web, BLoC, Dio

## 📝 Features

- AI-powered image editing with text prompts
- Job management and status tracking
- Before/after image comparison
- Multi-language support (EN/TR)
- Responsive web design

