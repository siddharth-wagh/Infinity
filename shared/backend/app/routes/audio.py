"""
Audio transcription endpoints
Handles audio file uploads and transcription using Whisper
"""

import logging
from typing import Optional

from fastapi import APIRouter, HTTPException, Depends, UploadFile, File, Form
from fastapi.responses import JSONResponse

from app.core.config import settings
from app.core.ai.whisper_engine import WhisperEngine
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


@router.post("/transcribe")
async def transcribe_audio(
    audio: UploadFile = File(...),
    language: Optional[str] = Form("en"),
    current_user: dict = Depends(get_current_user)
):
    """
    Transcribe audio file using Whisper (local or OpenAI API)
    
    Supports:
    - Local Whisper (free, offline)
    - OpenAI Whisper API (requires API key)
    
    Audio formats: mp3, wav, m4a, ogg, webm
    """
    try:
        logger.info(f"Transcribing audio file: {audio.filename} for user {current_user.get('id')}")
        
        # Validate file type
        allowed_extensions = settings.ALLOWED_AUDIO_EXTENSIONS
        file_extension = "." + (audio.filename.split(".")[-1].lower() if audio.filename else "")
        
        if file_extension not in allowed_extensions:
            raise HTTPException(
                status_code=400,
                detail=f"File type not allowed. Allowed types: {', '.join(allowed_extensions)}"
            )
        
        # Check file size
        audio_content = await audio.read()
        if len(audio_content) > settings.UPLOAD_MAX_SIZE_MB * 1024 * 1024:
            raise HTTPException(
                status_code=400,
                detail=f"File too large. Maximum size: {settings.UPLOAD_MAX_SIZE_MB}MB"
            )
        
        # Reset file pointer
        await audio.seek(0)
        
        # Transcribe using Whisper
        whisper = WhisperEngine()
        transcript = await whisper.transcribe(audio, language=language)
        
        logger.info(f"Transcription successful: {len(transcript)} characters")
        
        return JSONResponse(
            status_code=200,
            content={
                "transcript": transcript,
                "language": language,
                "success": True
            }
        )
        
    except HTTPException:
        raise
    except ValueError as e:
        logger.error(f"Transcription error: {e}")
        raise HTTPException(status_code=500, detail=str(e))
    except Exception as e:
        logger.error(f"Unexpected transcription error: {e}")
        raise HTTPException(status_code=500, detail=f"Error transcribing audio: {str(e)}")


@router.get("/supported-formats")
async def get_supported_formats():
    """Get list of supported audio formats"""
    return {
        "formats": settings.ALLOWED_AUDIO_EXTENSIONS,
        "max_size_mb": settings.UPLOAD_MAX_SIZE_MB,
        "providers": ["local_whisper", "openai_whisper_api"]
    }













