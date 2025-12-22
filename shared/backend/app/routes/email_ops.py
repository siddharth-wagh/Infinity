"""
Email operations endpoints
Handles daily summaries and bulk email operations
"""

import logging
from typing import List, Dict, Any, Optional
from datetime import datetime

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, EmailStr

from app.core.communications.email_service import EmailService
from app.middleware.auth_middleware import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter()


class DailySummaryRequest(BaseModel):
    """Request model for daily summary email"""
    mfdEmail: EmailStr
    summaryData: Dict[str, Any]


class BulkDailySummaryRequest(BaseModel):
    """Request model for bulk daily summary emails"""
    mfds: List[Dict[str, Any]]  # List of dicts with 'email', 'name', 'summaryData'


class EmailResponse(BaseModel):
    """Response model for email operations"""
    success: bool
    message: str
    error: Optional[str] = None


class BulkEmailResponse(BaseModel):
    """Response model for bulk email operations"""
    success: bool
    message: str
    sent: int
    failed: int
    total: int
    failed_mfds: List[Dict[str, Any]]


def generate_daily_summary_html(summary_data: Dict[str, Any], mfd_name: str = "MFD") -> str:
    """Generate HTML email body for daily summary"""
    today = datetime.now()
    date_str = today.strftime("%d/%m/%Y")
    
    # Extract data from summary
    nca_tasks = summary_data.get('ncaTasks', [])
    ebu_tasks = summary_data.get('ebuTasks', [])
    touchpoints = summary_data.get('touchpoints', [])
    total_items = summary_data.get('totalItems', 0)
    
    # Generate task lists
    nca_html = ""
    if nca_tasks:
        nca_html = "<h3>📋 NCA Tasks</h3><ul>"
        for task in nca_tasks[:5]:
            nca_html += f"<li>{task.get('title', 'NCA Task')}</li>"
        nca_html += "</ul>"
    
    ebu_html = ""
    if ebu_tasks:
        ebu_html = "<h3>💰 EBU Tasks</h3><ul>"
        for task in ebu_tasks[:5]:
            ebu_html += f"<li>{task.get('title', 'EBU Task')}</li>"
        ebu_html += "</ul>"
    
    touchpoints_html = ""
    if touchpoints:
        touchpoints_html = "<h3>📞 Touchpoints</h3><ul>"
        for touchpoint in touchpoints[:5]:
            touchpoints_html += f"<li>{touchpoint.get('title', 'Touchpoint')}</li>"
        touchpoints_html += "</ul>"
    
    html_content = f"""
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Daily Summary - {date_str}</title>
        <style>
            body {{
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                line-height: 1.6;
                color: #333;
                max-width: 600px;
                margin: 0 auto;
                padding: 20px;
                background-color: #f8f9fa;
            }}
            .header {{
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                padding: 30px;
                border-radius: 10px;
                text-align: center;
                margin-bottom: 30px;
            }}
            .header h1 {{
                margin: 0;
                font-size: 28px;
                font-weight: 300;
            }}
            .summary-card {{
                background: white;
                padding: 25px;
                border-radius: 10px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                margin-bottom: 20px;
            }}
            .stats {{
                display: flex;
                justify-content: space-around;
                margin: 20px 0;
                flex-wrap: wrap;
            }}
            .stat-item {{
                text-align: center;
                padding: 15px;
                background: #f8f9fa;
                border-radius: 8px;
                margin: 5px;
                flex: 1;
                min-width: 120px;
            }}
            .stat-number {{
                font-size: 24px;
                font-weight: bold;
                color: #667eea;
            }}
            .section h3 {{
                color: #667eea;
                border-bottom: 2px solid #667eea;
                padding-bottom: 5px;
            }}
            .section ul {{
                list-style: none;
                padding: 0;
            }}
            .section li {{
                background: #f8f9fa;
                padding: 10px;
                margin: 5px 0;
                border-radius: 5px;
                border-left: 4px solid #667eea;
            }}
        </style>
    </head>
    <body>
        <div class="header">
            <h1>📊 Daily Summary</h1>
            <p>Hello {mfd_name}, here's your daily overview for {date_str}</p>
        </div>
        
        <div class="summary-card">
            <div class="stats">
                <div class="stat-item">
                    <div class="stat-number">{len(nca_tasks)}</div>
                    <div>NCA Tasks</div>
                </div>
                <div class="stat-item">
                    <div class="stat-number">{len(ebu_tasks)}</div>
                    <div>EBU Tasks</div>
                </div>
                <div class="stat-item">
                    <div class="stat-number">{len(touchpoints)}</div>
                    <div>Touchpoints</div>
                </div>
            </div>
        </div>
        
        <div class="summary-card">
            {nca_html}
            {ebu_html}
            {touchpoints_html}
        </div>
    </body>
    </html>
    """
    
    return html_content


@router.post("/daily-summary", response_model=EmailResponse)
async def send_daily_summary(
    request: DailySummaryRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Send daily summary email to a single MFD
    """
    try:
        logger.info(f"Sending daily summary to {request.mfdEmail}")
        
        # Generate HTML content
        mfd_name = request.summaryData.get('mfdName', 'MFD')
        html_content = generate_daily_summary_html(request.summaryData, mfd_name)
        
        # Send email
        subject = f"Daily Summary - {datetime.now().strftime('%d/%m/%Y')}"
        email_service = EmailService()
        result = email_service.send_email(request.mfdEmail, subject, html_content)
        
        if result['success']:
            return EmailResponse(
                success=True,
                message=f"Daily summary sent successfully to {request.mfdEmail}"
            )
        else:
            raise HTTPException(
                status_code=500,
                detail=result.get('error', 'Failed to send email')
            )
            
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error sending daily summary: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/bulk-daily-summary", response_model=BulkEmailResponse)
async def send_bulk_daily_summary(
    request: BulkDailySummaryRequest,
    current_user: dict = Depends(get_current_user)
):
    """
    Send daily summary emails to multiple MFDs
    """
    try:
        logger.info(f"Sending bulk daily summary to {len(request.mfds)} MFDs")
        
        sent_count = 0
        failed_count = 0
        failed_mfds = []
        
        email_service = EmailService()
        
        for mfd in request.mfds:
            try:
                mfd_email = mfd.get('email')
                mfd_name = mfd.get('name', 'MFD')
                summary_data = mfd.get('summaryData', {})
                
                if not mfd_email:
                    failed_count += 1
                    failed_mfds.append({"email": mfd_email, "error": "No email address"})
                    continue
                
                # Generate HTML content
                html_content = generate_daily_summary_html(summary_data, mfd_name)
                
                # Send email
                subject = f"Daily Summary - {datetime.now().strftime('%d/%m/%Y')}"
                result = email_service.send_email(mfd_email, subject, html_content)
                
                if result['success']:
                    sent_count += 1
                    logger.info(f"Daily summary sent successfully to {mfd_email}")
                else:
                    failed_count += 1
                    failed_mfds.append({
                        "email": mfd_email,
                        "error": result.get('error', 'Unknown error')
                    })
                    logger.error(f"Failed to send daily summary to {mfd_email}: {result.get('error')}")
                    
            except Exception as e:
                failed_count += 1
                failed_mfds.append({
                    "email": mfd.get('email', 'Unknown'),
                    "error": str(e)
                })
                logger.error(f"Error processing MFD {mfd.get('email', 'Unknown')}: {e}")
        
        logger.info(f"Bulk email completed: {sent_count} sent, {failed_count} failed")
        
        return BulkEmailResponse(
            success=True,
            message=f"Bulk email completed: {sent_count} sent, {failed_count} failed",
            sent=sent_count,
            failed=failed_count,
            total=len(request.mfds),
            failed_mfds=failed_mfds
        )
        
    except Exception as e:
        logger.error(f"Error in send_bulk_daily_summary: {e}")
        raise HTTPException(status_code=500, detail=str(e))













