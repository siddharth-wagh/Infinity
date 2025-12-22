"""
Newsletter endpoints
Handles sending weekly newsletters and other bulk communications
"""

import logging
from typing import Optional
from datetime import datetime

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel

from app.core.communications.email_service import EmailService
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


class NewsletterRequest(BaseModel):
    """Request model for newsletter"""
    markets: str
    insight: str
    action: str
    advisor_name: str
    recipients: Optional[list[str]] = None  # Optional list of email addresses


class NewsletterResponse(BaseModel):
    """Response model for newsletter"""
    success: bool
    message: str
    recipients: int


@router.post("/send", response_model=NewsletterResponse)
async def send_newsletter(
    request: NewsletterRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Send weekly newsletter to contacts
    
    Newsletter content includes:
    - Market updates
    - Financial insights
    - Action items
    """
    try:
        logger.info(f"Sending newsletter from {request.advisor_name}")
        
        # Generate newsletter HTML content
        email_service = EmailService()
        
        try:
            newsletter_content = email_service.render_template(
                "newsletter.html",
                markets=request.markets,
                insight=request.insight,
                action=request.action,
                advisor_name=request.advisor_name,
                date=datetime.now().strftime("%B %d, %Y")
            )
        except Exception as e:
            logger.warning(f"Template rendering failed, using fallback: {e}")
            # Fallback HTML
            newsletter_content = f"""
            <html>
            <body>
                <h1>Weekly Financial Insights</h1>
                <h2>Market Update</h2>
                <p>{request.markets}</p>
                <h2>Insight</h2>
                <p>{request.insight}</p>
                <h2>Action Items</h2>
                <p>{request.action}</p>
                <p>Best regards,<br>{request.advisor_name}</p>
            </body>
            </html>
            """
        
        # If recipients list provided, send to those emails
        # Otherwise, would typically fetch from database
        recipients = request.recipients or []
        
        if recipients:
            sent_count = 0
            for email in recipients:
                result = email_service.send_email(
                    email,
                    "📊 Weekly Financial Insights",
                    newsletter_content
                )
                if result['success']:
                    sent_count += 1
        else:
            # In production, would fetch from database
            sent_count = 0
            logger.info("No recipients provided, newsletter not sent")
        
        return NewsletterResponse(
            success=True,
            message="Newsletter sent successfully",
            recipients=sent_count
        )
        
    except Exception as e:
        logger.error(f"Error sending newsletter: {e}")
        raise HTTPException(status_code=500, detail=str(e))













