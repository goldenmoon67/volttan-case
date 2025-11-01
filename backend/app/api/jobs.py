
import asyncio
from typing import Optional

from fastapi import APIRouter, Depends, UploadFile, File, Form, BackgroundTasks, HTTPException, Query
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.models.job import JobStatus
from app.schemas.job import JobResponse, JobListResponse
from app.services.job_service import JobService
from app.services.image_service import ImageService
from app.services.fal_service import FalService
from app.core.exceptions import (
    AppException,
    JobNotFoundException,
    FalAPIException,
    ImageProcessingException
)

router = APIRouter(prefix="/api/jobs", tags=["jobs"])

image_service = ImageService()
fal_service = FalService()


async def process_job_async(job_id: str, image_path: str, prompt: str):
  
    from app.db.session import SessionLocal
    from app.schemas.job import JobStatusUpdate
    
    db = SessionLocal()
    
    try:
        JobService.update_job_status(
            db,
            job_id,
            JobStatusUpdate(status=JobStatus.PROCESSING)
        )
        
        result = await fal_service.submit_edit_job(image_path, prompt)
        
      
        image_url = None
        if "images" in result:
            images = result.get("images", [])
            if images:
                image_url = images[0].get("url")
        elif "image" in result:
            image = result.get("image", {})
            if image:
                image_url = image.get("url")
        
        if image_url:
            JobService.update_job_status(
                db,
                job_id,
                JobStatusUpdate(
                    status=JobStatus.COMPLETED,
                    result_image_url=image_url
                )
            )
        else:
            raise FalAPIException("No image URL in result", details=result)
            
    except Exception as e:
        error_message = str(e)
        JobService.update_job_status(
            db,
            job_id,
            JobStatusUpdate(
                status=JobStatus.FAILED,
                error_message=error_message
            )
        )
    finally:
        db.close()


@router.post("", response_model=JobResponse, status_code=201)
async def create_job(
    background_tasks: BackgroundTasks,
    prompt: str = Form(..., description="Image editing prompt"),
    image: UploadFile = File(..., description="Image to edit"),
    db: Session = Depends(get_db)
):
    
    try:
        image_content = await image.read()
        
        image_path = image_service.save_image(image_content, image.filename)
        
        from app.schemas.job import JobCreate
        job = JobService.create_job(
            db,
            JobCreate(prompt=prompt),
            image_path
        )
        
        background_tasks.add_task(
            process_job_async,
            job.id,
            image_path,
            prompt
        )
        
        return job
        
    except ImageProcessingException as e:
        raise HTTPException(status_code=e.status_code, detail=e.message)
    except AppException as e:
        raise HTTPException(status_code=e.status_code, detail=e.message)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")


@router.get("/{job_id}", response_model=JobResponse)
def get_job(
    job_id: str,
    db: Session = Depends(get_db)
):
   
    try:
        job = JobService.get_job(db, job_id)
        return job
    except JobNotFoundException as e:
        raise HTTPException(status_code=e.status_code, detail=e.message)
    except AppException as e:
        raise HTTPException(status_code=e.status_code, detail=e.message)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")


@router.get("", response_model=JobListResponse)
def get_jobs(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(50, ge=1, le=100, description="Items per page"),
    status: Optional[JobStatus] = Query(None, description="Filter by status"),
    db: Session = Depends(get_db)
):
   
    try:
        skip = (page - 1) * page_size
        jobs, total = JobService.get_all_jobs(db, skip=skip, limit=page_size, status=status)
        
        return JobListResponse(
            jobs=jobs,
            total=total,
            page=page,
            page_size=page_size
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")


@router.get("/stats/summary")
def get_job_stats(db: Session = Depends(get_db)):
  
    try:
        stats = JobService.get_job_statistics(db)
        return stats
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")


@router.delete("/{job_id}", status_code=204)
def delete_job(
    job_id: str,
    db: Session = Depends(get_db)
):
  
    try:
        job = JobService.get_job(db, job_id)
        
        if job.original_image_path:
            image_service.delete_image(job.original_image_path)
        
        JobService.delete_job(db, job_id)
        
        return None
    except JobNotFoundException as e:
        raise HTTPException(status_code=e.status_code, detail=e.message)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

