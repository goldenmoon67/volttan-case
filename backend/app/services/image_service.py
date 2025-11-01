"""Image processing service."""

import os
import uuid
from pathlib import Path
from typing import BinaryIO

from PIL import Image

from app.core.config import get_settings
from app.core.exceptions import ImageProcessingException

settings = get_settings()


class ImageService:

    def __init__(self):
        self.upload_dir = Path(settings.upload_dir)
        self.upload_dir.mkdir(parents=True, exist_ok=True)
        self.max_size = settings.max_upload_size
        self.allowed_extensions = {".jpg", ".jpeg", ".png", ".webp", ".gif"}

    def validate_image(self, file_content: bytes, filename: str) -> None:
       
        if len(file_content) > self.max_size:
            max_mb = self.max_size / (1024 * 1024)
            raise ImageProcessingException(
                f"File size exceeds maximum allowed size of {max_mb}MB"
            )

        ext = Path(filename).suffix.lower()
        if ext not in self.allowed_extensions:
            raise ImageProcessingException(
                f"File type '{ext}' not allowed. Allowed types: {', '.join(self.allowed_extensions)}"
            )

        try:
            from io import BytesIO
            image = Image.open(BytesIO(file_content))
            image.verify()
        except Exception as e:
            raise ImageProcessingException(f"Invalid image file: {str(e)}")

    def save_image(self, file_content: bytes, original_filename: str) -> str:
      
        try:
            self.validate_image(file_content, original_filename)

            ext = Path(original_filename).suffix.lower()
            unique_filename = f"{uuid.uuid4()}{ext}"
            file_path = self.upload_dir / unique_filename

            with open(file_path, "wb") as f:
                f.write(file_content)

            return str(file_path)

        except ImageProcessingException:
            raise
        except Exception as e:
            raise ImageProcessingException(f"Failed to save image: {str(e)}")

    def delete_image(self, file_path: str) -> None:
       
        try:
            if file_path and os.path.exists(file_path):
                os.remove(file_path)
        except Exception:
            # Silent fail - file might already be deleted
            pass

    def get_image_info(self, file_path: str) -> dict:
       
        try:
            with Image.open(file_path) as img:
                return {
                    "width": img.width,
                    "height": img.height,
                    "format": img.format,
                    "mode": img.mode,
                    "size_bytes": os.path.getsize(file_path)
                }
        except Exception as e:
            raise ImageProcessingException(f"Failed to read image info: {str(e)}")

