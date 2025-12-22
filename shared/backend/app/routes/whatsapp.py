"""
WhatsApp messaging endpoints
Handles sending WhatsApp messages via Facebook Graph API
"""

import logging
from typing import List, Dict, Any, Optional

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel

from app.core.communications.whatsapp_service import WhatsAppService
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


class SendMessageRequest(BaseModel):
    """Request model for sending WhatsApp message"""
    phone_number: str
    message: str


class SendBulkMessageRequest(BaseModel):
    """Request model for sending bulk WhatsApp messages"""
    recipients: List[Dict[str, str]]  # List of dicts with 'phone' and optional 'name'
    message_template: str  # Can use {name} placeholder


class MessageResponse(BaseModel):
    """Response model for message operations"""
    success: bool
    message_id: Optional[str] = None
    error: Optional[str] = None


class BulkMessageResponse(BaseModel):
    """Response model for bulk message operations"""
    success: bool
    sent: int
    failed: int
    total: int
    failed_recipients: List[Dict[str, Any]]


@router.post("/send", response_model=MessageResponse)
async def send_message(
    request: SendMessageRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Send WhatsApp message to a single recipient
    
    Phone number can be provided with or without country code.
    If no country code, assumes India (+91).
    """
    try:
        logger.info(f"Sending WhatsApp message to {request.phone_number}")
        
        whatsapp = WhatsAppService()
        result = whatsapp.send_message(request.phone_number, request.message)
        
        if result['success']:
            return MessageResponse(
                success=True,
                message_id=result.get('message_id')
            )
        else:
            raise HTTPException(
                status_code=500,
                detail=result.get('error', 'Failed to send message')
            )
            
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error sending WhatsApp message: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/send-bulk", response_model=BulkMessageResponse)
async def send_bulk_messages(
    request: SendBulkMessageRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Send bulk WhatsApp messages to multiple recipients
    
    Message template can use {name} placeholder for personalization.
    """
    try:
        logger.info(f"Sending bulk WhatsApp messages to {len(request.recipients)} recipients")
        
        whatsapp = WhatsAppService()
        result = whatsapp.send_bulk_messages(request.recipients, request.message_template)
        
        return BulkMessageResponse(**result)
        
    except Exception as e:
        logger.error(f"Error sending bulk WhatsApp messages: {e}")
        raise HTTPException(status_code=500, detail=str(e))













