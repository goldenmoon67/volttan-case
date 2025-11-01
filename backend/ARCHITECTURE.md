# Architecture Documentation

## System Architecture

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│   Flutter   │─────▶│   FastAPI   │─────▶│   fal.ai   │
│   Frontend  │      │   Backend   │      │     API    │
└─────────────┘      └─────────────┘      └─────────────┘
                            │
                            ▼
                     ┌─────────────┐
                     │   SQLite    │
                     │  Database   │
                     └─────────────┘
```

## Layered Architecture

### API Layer (`app/api/`)
- Request/response handling
- Validation using Pydantic
- Background task scheduling

### Service Layer (`app/services/`)
- **FalService**: fal.ai API integration (synchronous endpoint)
- **ImageService**: Image validation and storage
- **JobService**: Database operations

### Data Layer (`app/models/`, `app/db/`)
- SQLAlchemy ORM models
- Database session management

## Request Flow

1. **Client** uploads image + prompt → `POST /api/jobs`
2. **Backend** validates image, saves to disk, creates job (status: pending)
3. **Background task** calls fal.ai (synchronous endpoint)
4. **fal.ai** returns edited image directly (no polling)
5. **Backend** updates job status to completed, saves result URL
6. **Client** polls `GET /api/jobs/{id}` for status

## Technology Stack

- **FastAPI**: Async web framework
- **SQLAlchemy**: ORM for database
- **httpx**: Async HTTP client
- **Pillow**: Image validation

## Design Patterns

- **Service Layer**: Business logic separation
- **Repository Pattern**: Database abstraction
- **Background Tasks**: Async job processing
- **Dependency Injection**: FastAPI's `Depends()`

## Data Models

**Job Model:**
```python
- id: UUID
- status: Enum (pending, processing, completed, failed)
- prompt: String
- original_image_path: String
- result_image_url: String
- created_at, updated_at: Timestamps
```

## fal.ai Integration

**Endpoint**: `https://fal.run/fal-ai/nano-banana/edit`

**Flow**:
1. Convert image to base64
2. POST to fal.ai (synchronous)
3. Receive result directly
4. Extract image URL from response

**No polling needed** - synchronous endpoint returns result immediately.

## Security

- Input validation (file type, size)
- SQL injection protection (ORM)
- CORS configuration
- Environment variable management
