"""Job database model."""

from datetime import datetime
from enum import Enum
from typing import Optional

from sqlalchemy import Column, String, DateTime, Text, Integer, Enum as SQLEnum
from sqlalchemy.sql import func

from app.db.session import Base


class JobStatus(str, Enum):
   
    PENDING = "pending"
    PROCESSING = "processing"
    COMPLETED = "completed"
    FAILED = "failed"


class Job(Base):
 
    
    __tablename__ = "jobs"

    id = Column(String(36), primary_key=True, index=True)
    status = Column(SQLEnum(JobStatus), default=JobStatus.PENDING, nullable=False)
    prompt = Column(Text, nullable=False)
    original_image_path = Column(String(500))
    result_image_url = Column(String(1000))
    error_message = Column(Text)
    fal_request_id = Column(String(100))
    
    # Metadata
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())

    def __repr__(self) -> str:
        return f"<Job(id={self.id}, status={self.status}, prompt={self.prompt[:30]}...)>"

