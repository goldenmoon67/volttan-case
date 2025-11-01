"""Job-related Pydantic schemas."""

from datetime import datetime
from typing import Optional, List

from pydantic import BaseModel, Field

from app.models.job import JobStatus


class JobCreate(BaseModel):
    prompt: str = Field(..., min_length=1, max_length=5000, description="Image editing prompt")


class JobStatusUpdate(BaseModel):
    status: JobStatus
    result_image_url: Optional[str] = None
    error_message: Optional[str] = None
    fal_request_id: Optional[str] = None


class JobResponse(BaseModel):
    id: str
    status: JobStatus
    prompt: str
    original_image_path: Optional[str] = None
    result_image_url: Optional[str] = None
    error_message: Optional[str] = None
    fal_request_id: Optional[str] = None
    created_at: datetime
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class JobListResponse(BaseModel):
    jobs: List[JobResponse]
    total: int
    page: int = 1
    page_size: int = 50

