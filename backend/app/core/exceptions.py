"""Custom application exceptions."""

from typing import Any, Dict, Optional


class AppException(Exception):

    def __init__(
        self,
        message: str,
        status_code: int = 500,
        details: Optional[Dict[str, Any]] = None
    ):
        self.message = message
        self.status_code = status_code
        self.details = details or {}
        super().__init__(self.message)


class JobNotFoundException(AppException):

    def __init__(self, job_id: str):
        super().__init__(
            message=f"Job with ID '{job_id}' not found",
            status_code=404,
            details={"job_id": job_id}
        )


class FalAPIException(AppException):

    def __init__(self, message: str, details: Optional[Dict[str, Any]] = None):
        super().__init__(
            message=f"fal.ai API error: {message}",
            status_code=502,
            details=details or {}
        )


class ImageProcessingException(AppException):

    def __init__(self, message: str):
        super().__init__(
            message=f"Image processing error: {message}",
            status_code=400
        )


class ValidationException(AppException):

    def __init__(self, message: str, details: Optional[Dict[str, Any]] = None):
        super().__init__(
            message=f"Validation error: {message}",
            status_code=422,
            details=details or {}
        )

