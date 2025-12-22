"""
Audio transcription using Whisper (local or OpenAI API)
"""

import logging
import os
import tempfile
from typing import Optional

from app.core.config import settings
from app.core.ai.openai_client import OpenAIService

logger = logging.getLogger(__name__)


class WhisperEngine:
    """Handles audio transcription using Whisper"""
    
    def __init__(self):
        self.openai_service = OpenAIService() if settings.OPENAI_API_KEY else None
        self.use_local = settings.USE_LOCAL_WHISPER
    
    async def transcribe(self, audio_file, language: str = "en") -> str:
        """
        Transcribe audio file using Whisper
        
        Args:
            audio_file: UploadFile or file-like object
            language: Language code (en, hi, mr, gu, etc.)
        
        Returns:
            Transcribed text
        """
        # Try local Whisper first if enabled
        if self.use_local:
            try:
                return await self._transcribe_local(audio_file, language)
            except Exception as e:
                logger.warning(f"Local Whisper failed: {e}, falling back to OpenAI API")
        
        # Fallback to OpenAI Whisper API
        if self.openai_service:
            return await self._transcribe_openai(audio_file, language)
        
        raise ValueError("Neither local Whisper nor OpenAI API is configured")
    
    async def _transcribe_local(self, audio_file, language: str) -> str:
        """Transcribe using local Whisper model"""
        try:
            import whisper
            
            # Setup ffmpeg path if needed (Windows)
            self._setup_ffmpeg_path()
            
            # Save uploaded file to temp location
            with tempfile.NamedTemporaryFile(delete=False, suffix='.wav') as temp_file:
                content = await audio_file.read()
                temp_file.write(content)
                temp_path = temp_file.name
            
            try:
                # Load Whisper model
                model_name = settings.LOCAL_WHISPER_MODEL_PATH or "base"
                logger.info(f"Loading Whisper model: {model_name}")
                model = whisper.load_model(model_name)
                
                # Transcribe
                logger.info(f"Transcribing audio file: {temp_path}")
                result = model.transcribe(temp_path, language=language)
                transcript = result["text"].strip()
                
                logger.info(f"Transcription successful: {len(transcript)} characters")
                return transcript
                
            finally:
                # Cleanup temp file
                try:
                    os.remove(temp_path)
                except:
                    pass
                    
        except ImportError:
            logger.error("Local Whisper not installed. Install with: pip install openai-whisper")
            raise
        except Exception as e:
            logger.error(f"Local Whisper transcription error: {e}")
            raise
    
    async def _transcribe_openai(self, audio_file, language: str) -> str:
        """Transcribe using OpenAI Whisper API"""
        if not self.openai_service:
            raise ValueError("OpenAI API not configured")
        
        try:
            # Save uploaded file to temp location
            with tempfile.NamedTemporaryFile(delete=False, suffix='.wav') as temp_file:
                content = await audio_file.read()
                temp_file.write(content)
                temp_path = temp_file.name
            
            try:
                # Use OpenAI Whisper API
                with open(temp_path, 'rb') as audio_file_handle:
                    transcript = await self.openai_service.transcribe_audio(
                        audio_file=audio_file_handle,
                        language=language,
                        model=settings.WHISPER_MODEL
                    )
                
                logger.info(f"OpenAI transcription successful: {len(transcript)} characters")
                return transcript
                
            finally:
                # Cleanup temp file
                try:
                    os.remove(temp_path)
                except:
                    pass
                    
        except Exception as e:
            logger.error(f"OpenAI Whisper transcription error: {e}")
            raise
    
    def _setup_ffmpeg_path(self):
        """Setup ffmpeg path for Windows"""
        if os.name != 'nt':  # Not Windows
            return
        
        ffmpeg_paths = [
            r"C:\ffmpeg\bin",
            r"C:\Users\Admin\Downloads\ffmpeg-8.0-essentials_build\ffmpeg-8.0-essentials_build\bin",
            r"C:\Program Files\ffmpeg\bin",
        ]
        
        current_path = os.environ.get("PATH", "")
        for ffmpeg_path in ffmpeg_paths:
            if os.path.exists(ffmpeg_path) and ffmpeg_path not in current_path:
                os.environ["PATH"] = f"{ffmpeg_path};{current_path}"
                logger.info(f"Added ffmpeg to PATH: {ffmpeg_path}")
                break













