"""
Minutes of Meeting (MoM) extraction endpoints
Extracts Touchpoints and EBUs from meeting text
"""

import logging
from typing import List, Optional

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel

from app.core.ai.mom_extractor import MoMExtractor
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


class TouchpointToCreate(BaseModel):
    """Touchpoint data structure"""
    title: str
    date: str  # ISO format: YYYY-MM-DD
    time: Optional[str] = None  # HH:MM format or null
    notes: Optional[str] = None
    source: str = "MOMENTS_OF_MEETING_AUTO"


class EbuToCreate(BaseModel):
    """EBU (Business Opportunity) data structure"""
    ebu_type: str  # "SIP" | "LUMPSUM" | "HEALTH_INSURANCE" | "LIFE_INSURANCE" | "OTHER"
    product_label: str
    amount: Optional[float] = None
    amount_original_text: Optional[str] = None
    currency: str = "INR"
    frequency: str  # "MONTHLY" | "ONE_TIME" | "YEARLY" | "UNKNOWN"
    scheduled_date: Optional[str] = None  # ISO format: YYYY-MM-DD
    notes: Optional[str] = None
    source: str = "MOMENTS_OF_MEETING_AUTO"


class MinutesOfMeetingExtractionRequest(BaseModel):
    """Request model for MoM extraction"""
    client_id: str
    minutes_of_meeting_text: str
    today_date: str  # ISO format: YYYY-MM-DD


class MinutesOfMeetingExtractionResponse(BaseModel):
    """Response model for MoM extraction"""
    client_id: str
    touchpoints_to_create: List[TouchpointToCreate]
    ebus_to_create: List[EbuToCreate]


@router.post("/extract", response_model=MinutesOfMeetingExtractionResponse)
async def extract_minutes_of_meeting(
    request: MinutesOfMeetingExtractionRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Extract Touchpoints and EBUs from Minutes of Meeting text
    
    This endpoint:
    - Analyzes meeting text using OpenAI GPT-4o-mini
    - Extracts scheduled meetings/calls (Touchpoints)
    - Extracts investment/insurance commitments (EBUs)
    - Automatically creates them in the database
    
    Returns the extracted data before database creation.
    """
    try:
        logger.info(f"Processing MoM extraction for client: {request.client_id}")
        
        # Get user ID for RLS
        mfd_user_id = current_user.get('id') if current_user else None
        logger.info(f"MoM extraction for MFD user: {mfd_user_id}")
        
        # Initialize extractor with user ID for RLS
        extractor = MoMExtractor(mfd_user_id=mfd_user_id)
        
        # Extract Touchpoints and EBUs
        result = await extractor.extract(
            client_id=request.client_id,
            minutes_of_meeting_text=request.minutes_of_meeting_text,
            today_date=request.today_date
        )
        
        logger.info(f"Extraction successful: {len(result.get('touchpoints_to_create', []))} touchpoints, {len(result.get('ebus_to_create', []))} EBUs")
        
        return MinutesOfMeetingExtractionResponse(
            client_id=result['client_id'],
            touchpoints_to_create=[
                TouchpointToCreate(**tp) for tp in result.get('touchpoints_to_create', [])
            ],
            ebus_to_create=[
                EbuToCreate(**ebu) for ebu in result.get('ebus_to_create', [])
            ]
        )
        
    except ValueError as e:
        logger.error(f"MoM extraction error: {e}")
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        logger.error(f"Unexpected MoM extraction error: {e}")
        raise HTTPException(status_code=500, detail=f"Error extracting MoM: {str(e)}")

