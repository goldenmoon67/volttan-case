"""Health check endpoints."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import text

from app.db.session import get_db
from app.core.config import get_settings

router = APIRouter(prefix="/api", tags=["health"])

settings = get_settings()


@router.get("/health")
def health_check():
    """
    Basic health check endpoint.
    
    Returns service status and version.
    """
    return {
        "status": "healthy",
        "service": settings.app_name,
        "version": settings.app_version
    }


@router.get("/health/db")
def database_health_check(db: Session = Depends(get_db)):
    """
    Database health check endpoint.
    
    Verifies database connectivity.
    """
    try:
        # Try a simple query - SQLAlchemy 2.0 syntax
        db.execute(text("SELECT 1"))
        return {
            "status": "healthy",
            "database": "connected"
        }
    except Exception as e:
        return {
            "status": "unhealthy",
            "database": "disconnected",
            "error": str(e)
        }

