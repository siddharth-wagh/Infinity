"""
OpenAI client wrapper for Advisor 360
Manages OpenAI API interactions for GPT, Whisper, and other services
"""

import logging
from typing import Optional, List, Dict, Any
import openai
from openai import OpenAI

from app.core.config import settings

logger = logging.getLogger(__name__)

# Global OpenAI client instance
_openai_client: Optional[OpenAI] = None


def init_openai() -> Optional[OpenAI]:
    """Initialize OpenAI client"""
    global _openai_client
    
    if not settings.OPENAI_API_KEY:
        logger.warning("⚠️ OpenAI API key not configured")
        return None
    
    try:
        _openai_client = OpenAI(api_key=settings.OPENAI_API_KEY)
        logger.info("✅ OpenAI client initialized successfully")
        logger.info(f"   Default model: {settings.OPENAI_MODEL}")
        logger.info(f"   Temperature: {settings.OPENAI_TEMPERATURE}")
        return _openai_client
    except Exception as e:
        logger.error(f"❌ Failed to initialize OpenAI client: {e}")
        return None


def get_openai() -> Optional[OpenAI]:
    """Get OpenAI client instance"""
    global _openai_client
    
    if _openai_client is None:
        _openai_client = init_openai()
    
    return _openai_client


class OpenAIService:
    """Service class for OpenAI operations"""
    
    def __init__(self):
        self.client = get_openai()
        if not self.client:
            raise ValueError("OpenAI client not initialized")
    
    async def chat_completion(
        self,
        messages: List[Dict[str, str]],
        model: Optional[str] = None,
        temperature: Optional[float] = None,
        max_tokens: Optional[int] = None,
        system_prompt: Optional[str] = None,
        **kwargs
    ) -> Optional[str]:
        """
        Get chat completion from OpenAI
        
        Args:
            messages: List of message dicts with 'role' and 'content'
            model: Model to use (defaults to settings.OPENAI_MODEL)
            temperature: Temperature for sampling
            max_tokens: Maximum tokens to generate
            system_prompt: System message to prepend
            **kwargs: Additional parameters for OpenAI API
        
        Returns:
            Generated text or None on error
        """
        try:
            # Prepare messages
            final_messages = []
            if system_prompt:
                final_messages.append({"role": "system", "content": system_prompt})
            final_messages.extend(messages)
            
            # Call OpenAI API
            response = self.client.chat.completions.create(
                model=model or settings.OPENAI_MODEL,
                messages=final_messages,
                temperature=temperature or settings.OPENAI_TEMPERATURE,
                max_tokens=max_tokens or settings.OPENAI_MAX_TOKENS,
                **kwargs
            )
            
            return response.choices[0].message.content
            
        except Exception as e:
            logger.error(f"OpenAI chat completion error: {e}")
            return None
    
    async def transcribe_audio(
        self,
        audio_file,
        model: str = "whisper-1",
        language: Optional[str] = None,
        prompt: Optional[str] = None,
        **kwargs
    ) -> Optional[str]:
        """
        Transcribe audio using OpenAI Whisper
        
        Args:
            audio_file: Audio file object or path
            model: Whisper model to use
            language: Language code (e.g., 'en', 'hi')
            prompt: Optional prompt to guide transcription
            **kwargs: Additional parameters
        
        Returns:
            Transcribed text or None on error
        """
        try:
            transcription = self.client.audio.transcriptions.create(
                model=model,
                file=audio_file,
                language=language,
                prompt=prompt,
                **kwargs
            )
            return transcription.text
            
        except Exception as e:
            logger.error(f"Whisper transcription error: {e}")
            return None
    
    async def text_to_speech(
        self,
        text: str,
        voice: str = "alloy",
        model: str = "tts-1",
        response_format: str = "mp3",
        **kwargs
    ) -> Optional[bytes]:
        """
        Convert text to speech using OpenAI TTS
        
        Args:
            text: Text to convert
            voice: Voice to use (alloy, echo, fable, onyx, nova, shimmer)
            model: TTS model (tts-1 or tts-1-hd)
            response_format: Audio format (mp3, opus, aac, flac)
            **kwargs: Additional parameters
        
        Returns:
            Audio bytes or None on error
        """
        try:
            response = self.client.audio.speech.create(
                model=model,
                voice=voice,
                input=text,
                response_format=response_format,
                **kwargs
            )
            return response.content
            
        except Exception as e:
            logger.error(f"OpenAI TTS error: {e}")
            return None
    
    async def create_embedding(
        self,
        text: str,
        model: str = "text-embedding-ada-002"
    ) -> Optional[List[float]]:
        """
        Create embedding for text
        
        Args:
            text: Text to embed
            model: Embedding model to use
        
        Returns:
            Embedding vector or None on error
        """
        try:
            response = self.client.embeddings.create(
                model=model,
                input=text
            )
            return response.data[0].embedding
            
        except Exception as e:
            logger.error(f"OpenAI embedding error: {e}")
            return None













