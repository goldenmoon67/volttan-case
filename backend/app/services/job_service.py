"""Job management service."""

import uuid
from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.job import Job, JobStatus
from app.schemas.job import JobCreate, JobStatusUpdate
from app.core.exceptions import JobNotFoundException


class JobService:

    @staticmethod
    def create_job(db: Session, job_data: JobCreate, image_path: str) -> Job:
      
        job = Job(
            id=str(uuid.uuid4()),
            prompt=job_data.prompt,
            original_image_path=image_path,
            status=JobStatus.PENDING
        )
        
        db.add(job)
        db.commit()
        db.refresh(job)
        
        return job

    @staticmethod
    def get_job(db: Session, job_id: str) -> Job:
       
        job = db.query(Job).filter(Job.id == job_id).first()
        
        if not job:
            raise JobNotFoundException(job_id)
        
        return job

    @staticmethod
    def get_all_jobs(
        db: Session,
        skip: int = 0,
        limit: int = 50,
        status: Optional[JobStatus] = None
    ) -> tuple[List[Job], int]:
        
        query = db.query(Job)
        
        if status:
            query = query.filter(Job.status == status)
        
        total = query.count()
        jobs = query.order_by(Job.created_at.desc()).offset(skip).limit(limit).all()
        
        return jobs, total

    @staticmethod
    def update_job_status(
        db: Session,
        job_id: str,
        status_update: JobStatusUpdate
    ) -> Job:
       
        job = JobService.get_job(db, job_id)
        
        job.status = status_update.status
        
        if status_update.result_image_url:
            job.result_image_url = status_update.result_image_url
        
        if status_update.error_message:
            job.error_message = status_update.error_message
        
        if status_update.fal_request_id:
            job.fal_request_id = status_update.fal_request_id
        
        db.commit()
        db.refresh(job)
        
        return job

    @staticmethod
    def delete_job(db: Session, job_id: str) -> None:
       
        job = JobService.get_job(db, job_id)
        db.delete(job)
        db.commit()

    @staticmethod
    def get_job_statistics(db: Session) -> dict:
      
        total = db.query(Job).count()
        pending = db.query(Job).filter(Job.status == JobStatus.PENDING).count()
        processing = db.query(Job).filter(Job.status == JobStatus.PROCESSING).count()
        completed = db.query(Job).filter(Job.status == JobStatus.COMPLETED).count()
        failed = db.query(Job).filter(Job.status == JobStatus.FAILED).count()
        
        return {
            "total": total,
            "pending": pending,
            "processing": processing,
            "completed": completed,
            "failed": failed
        }

