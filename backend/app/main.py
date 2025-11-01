"""Main FastAPI application."""

import os
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles

from app.core.config import get_settings
from app.core.exceptions import AppException
from app.db.session import init_db
from app.api import jobs, health

settings = get_settings()


@asynccontextmanager
async def lifespan(app: FastAPI):
   
    print("🚀 Starting up application...")
    
    os.makedirs(settings.upload_dir, exist_ok=True)
    
    init_db()
    print("✅ Database initialized")
    
    yield
    
    print("👋 Shutting down application...")


app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description="AI-powered image editing backend using fal.ai",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.get_cors_origins(),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["*"]
)


@app.exception_handler(AppException)
async def app_exception_handler(request: Request, exc: AppException):
    """Handle custom application exceptions."""
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": exc.message,
            "details": exc.details
        }
    )


@app.exception_handler(Exception)
async def general_exception_handler(request: Request, exc: Exception):
    """Handle unexpected exceptions."""
    print(f"❌ Unhandled exception: {exc}")
    return JSONResponse(
        status_code=500,
        content={
            "error": "Internal server error",
            "details": {"message": str(exc)} if settings.debug else {}
        }
    )


app.include_router(health.router)
app.include_router(jobs.router)

upload_dir_absolute = os.path.abspath(settings.upload_dir)
app.mount("/uploads", StaticFiles(directory=upload_dir_absolute), name="uploads")


@app.get("/")
def root():
    """Root endpoint with API information."""
    return {
        "service": settings.app_name,
        "version": settings.app_version,
        "status": "running",
        "docs": "/docs",
        "endpoints": {
            "health": "/api/health",
            "jobs": "/api/jobs"
        }
    }


if __name__ == "__main__":
    import uvicorn
    
    uvicorn.run(
        "app.main:app",
        host=settings.host,
        port=settings.port,
        reload=settings.debug
    )

