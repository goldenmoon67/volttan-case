"""Application configuration management."""

from functools import lru_cache
from typing import List

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    app_name: str = "AI Image Editor Backend"
    app_version: str = "1.0.0"
    debug: bool = False

    fal_api_key: str

    database_url: str = "sqlite:///./app.db"

    allowed_origins: str = "*"

    host: str = "0.0.0.0"
    port: int = 8000

    max_upload_size: int = 10 * 1024 * 1024  
    upload_dir: str = "uploads"

    fal_model: str = "fal-ai/nano-banana/edit"
    fal_timeout: int = 300  

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore"
    )

    def get_cors_origins(self) -> List[str]:
        if self.allowed_origins == "*":
            return ["*"]
        return [origin.strip() for origin in self.allowed_origins.split(",")]


@lru_cache()
def get_settings() -> Settings:
    return Settings()

