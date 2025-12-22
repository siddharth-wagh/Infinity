"""
Health check endpoints for monitoring and status
"""

from datetime import datetime
from typing import Dict, Any

from fastapi import APIRouter, HTTPException

from app.core.config import settings
from app.core.supabase_client import get_supabase
from app.core.ai.openai_client import get_openai

router = APIRouter()


@router.get("/")
async def root() -> Dict[str, Any]:
    """Root endpoint with basic API information"""
    return {
        "name": "Advisor 360 Backend",
        "version": "2.0.0",
        "status": "running",
        "environment": settings.ENVIRONMENT,
        "timestamp": datetime.utcnow().isoformat(),
        "documentation": "/docs" if settings.DEBUG else "Disabled in production"
    }


@router.get("/health")
async def health_check() -> Dict[str, Any]:
    """
    Comprehensive health check endpoint
    Checks status of all integrated services
    """
    health_status = {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "environment": settings.ENVIRONMENT,
        "services": {}
    }
    
    # Check Supabase
    try:
        supabase = get_supabase()
        if supabase:
            # Try a simple query to verify connection
            supabase.from_("clients").select("id").limit(1).execute()
            health_status["services"]["supabase"] = "operational"
        else:
            health_status["services"]["supabase"] = "not configured"
    except Exception as e:
        health_status["services"]["supabase"] = f"error: {str(e)}"
        health_status["status"] = "degraded"
    
    # Check OpenAI
    try:
        openai = get_openai()
        if openai:
            health_status["services"]["openai"] = "operational"
        else:
            health_status["services"]["openai"] = "not configured"
    except Exception as e:
        health_status["services"]["openai"] = f"error: {str(e)}"
        health_status["status"] = "degraded"
    
    # Check WhatsApp configuration
    if settings.WA_PHONE_NUMBER_ID and settings.WA_ACCESS_TOKEN:
        health_status["services"]["whatsapp"] = "configured"
    else:
        health_status["services"]["whatsapp"] = "not configured"
    
    # Check Email configuration
    if settings.SMTP_USER and settings.SMTP_PASS:
        health_status["services"]["email"] = "configured"
    else:
        health_status["services"]["email"] = "not configured"
    
    # Check Google Sheets configuration
    if settings.GOOGLE_SHEETS_ENABLED and settings.GOOGLE_SERVICE_ACCOUNT_JSON:
        health_status["services"]["google_sheets"] = "configured"
    else:
        health_status["services"]["google_sheets"] = "not configured"
    
    return health_status


@router.get("/config")
async def config_status() -> Dict[str, Any]:
    """
    Configuration status endpoint (only available in debug mode)
    Shows which services are configured without exposing secrets
    """
    if not settings.DEBUG:
        raise HTTPException(status_code=404, detail="Not found")
    
    return {
        "environment": settings.ENVIRONMENT,
        "debug": settings.DEBUG,
        "services": settings.validate_required_services(),
        "features": {
            "scheduler": settings.SCHEDULER_ENABLED,
            "rate_limiting": settings.RATE_LIMIT_ENABLED,
            "google_sheets": settings.GOOGLE_SHEETS_ENABLED,
            "local_whisper": settings.USE_LOCAL_WHISPER,
        },
        "timezone": settings.TIMEZONE,
    }













