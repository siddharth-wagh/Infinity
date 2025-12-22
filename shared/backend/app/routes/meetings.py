"""
Meeting summarization endpoints
Handles meeting transcript summarization using AI
"""

import logging
from typing import Optional

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel

from app.core.ai.summarizer import MeetingSummarizer
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


class SummarizeMeetingRequest(BaseModel):
    """Request model for meeting summarization"""
    transcript: str


class SummarizeMeetingResponse(BaseModel):
    """Response model for meeting summarization"""
    summary: str
    success: bool


@router.post("/summarize", response_model=SummarizeMeetingResponse)
async def summarize_meeting(
    request: SummarizeMeetingRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Summarize a meeting transcript using AI
    
    Takes a meeting transcript and returns a concise summary
    """
    try:
        logger.info(f"Summarizing meeting transcript for user {current_user.get('id')}")
        
        if not request.transcript or not request.transcript.strip():
            raise HTTPException(status_code=400, detail="Transcript cannot be empty")
        
        summarizer = MeetingSummarizer()
        result = await summarizer.summarize(request.transcript)
        summary = result.get("summary", "") if isinstance(result, dict) else str(result)
        
        logger.info(f"Meeting summary generated successfully: {len(summary)} characters")
        
        return SummarizeMeetingResponse(
            summary=summary,
            success=True
        )
        
    except HTTPException:
        raise
    except ValueError as e:
        logger.error(f"Meeting summarization error: {e}")
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        logger.error(f"Unexpected meeting summarization error: {e}")
        raise HTTPException(status_code=500, detail=f"Error summarizing meeting: {str(e)}")

