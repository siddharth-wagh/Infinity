"""
Centralized configuration management for Advisor 360 Backend
Loads and validates all environment variables
"""

import os
from typing import List, Optional
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables"""
    
    # Application
    ENVIRONMENT: str = "development"
    DEBUG: bool = False
    PORT: int = 8000
    LOG_LEVEL: str = "INFO"
    
    # Security
    SECRET_KEY: str = "change-me-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    
    # CORS
    CORS_ORIGINS: List[str] = ["*"]
    
    # Database - Supabase
    SUPABASE_URL: Optional[str] = None
    SUPABASE_KEY: Optional[str] = None
    SUPABASE_SERVICE_ROLE_KEY: Optional[str] = None  # For bypassing RLS
    
    # AI Services - OpenAI
    OPENAI_API_KEY: Optional[str] = None
    OPENAI_MODEL: str = "gpt-4o-mini"
    OPENAI_TEMPERATURE: float = 0.7
    OPENAI_MAX_TOKENS: int = 4096
    
    # Whisper Configuration
    WHISPER_MODEL: str = "whisper-1"  # OpenAI Whisper API
    USE_LOCAL_WHISPER: bool = False
    LOCAL_WHISPER_MODEL_PATH: Optional[str] = None
    
    # Communication - WhatsApp
    WA_PHONE_NUMBER_ID: Optional[str] = None
    WA_ACCESS_TOKEN: Optional[str] = None
    WA_API_VERSION: str = "v20.0"
    
    # Communication - Email
    SMTP_HOST: str = "smtp.gmail.com"
    SMTP_PORT: int = 587
    SMTP_USER: Optional[str] = None
    SMTP_PASS: Optional[str] = None
    SMTP_USE_TLS: bool = True
    
    # Google Services
    GOOGLE_SERVICE_ACCOUNT_JSON: Optional[str] = None
    GOOGLE_SHEETS_ENABLED: bool = False
    
    # Timezone
    TIMEZONE: str = "Asia/Kolkata"
    
    # Scheduler
    SCHEDULER_ENABLED: bool = True
    BIRTHDAY_MESSAGE_HOUR: int = 9
    BIRTHDAY_MESSAGE_MINUTE: int = 0
    NEWSLETTER_DAY: str = "sun"  # Sunday
    NEWSLETTER_HOUR: int = 9
    NEWSLETTER_MINUTE: int = 0
    GOAL_DIGEST_HOUR: int = 9
    GOAL_DIGEST_MINUTE: int = 0
    
    # TTS Configuration
    TTS_PROVIDER: str = "gtts"  # gtts or openai
    GTTS_LANG: str = "en"
    GTTS_SLOW: bool = False
    
    # File Storage
    UPLOAD_MAX_SIZE_MB: int = 10
    ALLOWED_AUDIO_EXTENSIONS: List[str] = [".mp3", ".wav", ".m4a", ".ogg", ".webm"]
    TEMP_DIR: str = "/tmp/advisor360"
    
    # Rate Limiting
    RATE_LIMIT_ENABLED: bool = True
    RATE_LIMIT_PER_MINUTE: int = 60
    
    # Monitoring
    SENTRY_DSN: Optional[str] = None
    
    model_config = SettingsConfigDict(
        env_file=str(Path(__file__).parent.parent.parent.parent / ".env"),  # Look for .env in project root
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore"
    )
    
    def get_whatsapp_api_url(self) -> Optional[str]:
        """Get WhatsApp API URL"""
        if self.WA_PHONE_NUMBER_ID:
            return f"https://graph.facebook.com/{self.WA_API_VERSION}/{self.WA_PHONE_NUMBER_ID}/messages"
        return None
    
    def get_supabase_key(self) -> Optional[str]:
        """Get the appropriate Supabase key (service role if available, otherwise regular)"""
        return self.SUPABASE_SERVICE_ROLE_KEY or self.SUPABASE_KEY
    
    def validate_required_services(self) -> dict:
        """Validate which services are properly configured"""
        return {
            "supabase": bool(self.SUPABASE_URL and self.get_supabase_key()),
            "openai": bool(self.OPENAI_API_KEY),
            "whatsapp": bool(self.WA_PHONE_NUMBER_ID and self.WA_ACCESS_TOKEN),
            "email": bool(self.SMTP_USER and self.SMTP_PASS),
            "google_sheets": bool(self.GOOGLE_SHEETS_ENABLED and self.GOOGLE_SERVICE_ACCOUNT_JSON),
        }
    
    def is_production(self) -> bool:
        """Check if running in production"""
        return self.ENVIRONMENT.lower() == "production"


# Create settings instance
settings = Settings()

# Validate configuration on startup
if settings.is_production():
    services = settings.validate_required_services()
    for service, configured in services.items():
        if not configured and service in ["supabase", "openai"]:
            raise ValueError(f"Required service {service} is not properly configured for production")
