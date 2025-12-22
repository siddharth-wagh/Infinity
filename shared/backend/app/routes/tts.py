"""
Text-to-Speech endpoints
Handles TTS generation using gTTS (free) or OpenAI TTS
"""

import logging
import io
from typing import Optional

from fastapi import APIRouter, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel

from app.core.config import settings

logger = logging.getLogger(__name__)

router = APIRouter()


class TTSRequest(BaseModel):
    """Request model for TTS generation"""
    text: str
    lang: str = 'en'  # Language code: en, hi, mr, gu


@router.post("/generate")
@router.post("")  # Backward compatibility: /tts
async def generate_tts(request: TTSRequest):
    """
    Generate speech from text using gTTS (free, no billing required)
    
    Supports:
    - English (en)
    - Hindi (hi)
    - Marathi (mr)
    - Gujarati (gu)
    
    Returns MP3 audio stream
    """
    try:
        logger.info(f"Generating TTS for language: {request.lang}, text length: {len(request.text)}")
        
        # Use gTTS for free TTS (supports Indian languages)
        try:
            from gtts import gTTS
        except ImportError:
            logger.error("gTTS not installed. Install with: pip install gtts")
            raise HTTPException(status_code=500, detail="TTS service not available")
        
        # Map language codes
        lang_map = {
            'mr': 'mr',  # Marathi
            'gu': 'gu',  # Gujarati
            'hi': 'hi',  # Hindi
            'en': 'en',  # English
        }
        
        gtts_lang = lang_map.get(request.lang, 'en')
        
        # Generate speech using gTTS with Indian accent
        try:
            # Use Indian English for better accent
            if gtts_lang == 'en':
                tts = gTTS(text=request.text, lang='en', tld='co.in', slow=False)
            else:
                # For other languages, use standard gTTS
                tts = gTTS(text=request.text, lang=gtts_lang, slow=False)
        except Exception as e:
            logger.warning(f"gTTS generation error, trying fallback: {e}")
            # Fallback to standard gTTS
            tts = gTTS(text=request.text, lang=gtts_lang, slow=False)
        
        # Save to BytesIO buffer
        buffer = io.BytesIO()
        tts.write_to_fp(buffer)
        buffer.seek(0)
        
        logger.info(f"Generated TTS audio, size: {len(buffer.getvalue())} bytes")
        
        # Return as streaming response
        return StreamingResponse(
            io.BytesIO(buffer.getvalue()),
            media_type="audio/mpeg",
            headers={
                "Content-Disposition": "inline; filename=audio.mp3",
                "Content-Type": "audio/mpeg"
            }
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error generating TTS: {e}")
        raise HTTPException(status_code=500, detail=f"Error generating TTS: {str(e)}")


@router.get("/supported-languages")
async def get_supported_languages():
    """Get list of supported languages for TTS"""
    return {
        "languages": {
            "en": "English",
            "hi": "Hindi",
            "mr": "Marathi",
            "gu": "Gujarati"
        },
        "provider": "gTTS",
        "format": "mp3"
    }
