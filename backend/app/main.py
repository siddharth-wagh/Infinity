#!/usr/bin/env python3
"""
Advisor 360 Backend - Main FastAPI Application
Production-ready cloud backend for financial advisory platform
"""

import logging
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.utils.logger import setup_logging
from app.routes import (
    health,
    agent,
    meetings,
    audio,
    mom,
    whatsapp,
    email_ops,
    newsletters,
    tts,
    diary_notes,
    wa_onboarding,
    amc_meetings,
)

# Set up logging
setup_logging()
logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan manager"""
    # Startup
    logger.info("🚀 Starting Advisor 360 Backend...")
    logger.info(f"Environment: {settings.ENVIRONMENT}")
    logger.info(f"Debug mode: {settings.DEBUG}")
    
    # Initialize services
    from app.core.supabase_client import init_supabase
    from app.core.ai.openai_client import init_openai
    
    init_supabase()
    init_openai()
    
    logger.info("✅ All services initialized successfully")
    
    yield
    
    # Shutdown
    logger.info("👋 Shutting down Advisor 360 Backend...")


# Create FastAPI application
app = FastAPI(
    title="Advisor 360 Backend",
    description="Production-ready backend for financial advisory platform with AI capabilities",
    version="2.0.0",
    lifespan=lifespan,
    docs_url="/docs" if settings.DEBUG else None,
    redoc_url="/redoc" if settings.DEBUG else None,
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(health.router, tags=["Health"])
app.include_router(agent.router, prefix="/agent", tags=["AI Agent"])
app.include_router(meetings.router, prefix="/meetings", tags=["Meetings"])
app.include_router(audio.router, prefix="/audio", tags=["Audio"])
app.include_router(mom.router, prefix="/mom", tags=["Minutes of Meeting"])
app.include_router(whatsapp.router, prefix="/whatsapp", tags=["WhatsApp"])
app.include_router(email_ops.router, prefix="/email", tags=["Email Operations"])
app.include_router(newsletters.router, prefix="/newsletters", tags=["Newsletters"])
app.include_router(tts.router, prefix="/tts", tags=["Text-to-Speech"])
app.include_router(diary_notes.router, prefix="/diary-notes", tags=["Diary Notes Digitizer"])
app.include_router(wa_onboarding.router, prefix="/wa-onboarding", tags=["WhatsApp Onboarding"])
app.include_router(amc_meetings.router, prefix="/amc-meetings", tags=["AMC Meeting Recorder"])

# Backward compatibility routes (for Flutter app)
# These routes match the old endpoint structure
from fastapi import Request, HTTPException, UploadFile, File, Form
from fastapi.responses import JSONResponse

@app.post("/extract_minutes_of_meeting")
async def extract_minutes_of_meeting_legacy(request: Request):
    """Legacy endpoint: /extract_minutes_of_meeting -> /mom/extract"""
    from app.routes.mom import MinutesOfMeetingExtractionRequest
    from app.core.ai.mom_extractor import MoMExtractor
    from app.middleware.auth_middleware import get_user_from_token
    
    body = await request.json()
    
    # Get user ID from auth token for RLS
    mfd_user_id = None
    auth_header = request.headers.get("Authorization")
    if auth_header and auth_header.startswith("Bearer "):
        token = auth_header.replace("Bearer ", "")
        user = await get_user_from_token(token)
        mfd_user_id = user.get('id') if user else None
    
    # Map old field names to new ones
    mom_request = MinutesOfMeetingExtractionRequest(
        client_id=body.get("client_id"),
        minutes_of_meeting_text=body.get("minutes_of_meeting_text") or body.get("moments_of_meeting_text", ""),
        today_date=body.get("today_date")
    )
    
    extractor = MoMExtractor(mfd_user_id=mfd_user_id)
    result = await extractor.extract(
        client_id=mom_request.client_id,
        minutes_of_meeting_text=mom_request.minutes_of_meeting_text,
        today_date=mom_request.today_date
    )
    
    return JSONResponse(content=result)

@app.post("/transcribe_audio")
async def transcribe_audio_legacy(request: Request):
    """Legacy endpoint: /transcribe_audio -> /audio/transcribe"""
    from app.core.ai.whisper_engine import WhisperEngine
    
    # Handle multipart form data
    form = await request.form()
    audio_file = form.get("audio")
    
    if not audio_file:
        raise HTTPException(status_code=400, detail="No audio file provided")
    
    # Create a simple UploadFile-like wrapper
    class SimpleUploadFile:
        def __init__(self, file):
            self.filename = file.filename
            self._content = None
            self._file = file
            
        async def read(self):
            if self._content is None:
                self._content = await self._file.read()
            return self._content
            
        async def seek(self, pos):
            if hasattr(self._file, 'seek'):
                await self._file.seek(pos)
            self._content = None
    
    wrapped_file = SimpleUploadFile(audio_file)
    
    # Transcribe using WhisperEngine
    whisper = WhisperEngine()
    language = form.get("language", "en")
    transcript = await whisper.transcribe(wrapped_file, language=language)
    
    return JSONResponse(content={
        "transcript": transcript,
        "success": True
    })

@app.post("/send-daily-summary")
async def send_daily_summary_legacy(request: Request):
    """Legacy endpoint: /send-daily-summary -> /email/daily-summary"""
    from app.routes.email_ops import DailySummaryRequest, generate_daily_summary_html
    from app.core.communications.email_service import EmailService
    from datetime import datetime
    
    body = await request.json()
    
    # Map old request format to new format
    email_request = DailySummaryRequest(
        mfdEmail=body.get("mfdEmail"),
        summaryData=body.get("summaryData", {})
    )
    
    # Generate HTML and send email
    mfd_name = email_request.summaryData.get('mfdName', 'MFD')
    html_content = generate_daily_summary_html(email_request.summaryData, mfd_name)
    subject = f"Daily Summary - {datetime.now().strftime('%d/%m/%Y')}"
    
    email_service = EmailService()
    # EmailService.send_email is synchronous, run in executor
    import asyncio
    loop = asyncio.get_event_loop()
    result = await loop.run_in_executor(None, email_service.send_email, email_request.mfdEmail, subject, html_content)
    
    if result.get("success"):
        return JSONResponse(content={
            "success": True,
            "message": f"Daily summary sent successfully to {email_request.mfdEmail}"
        })
    else:
        raise HTTPException(status_code=500, detail=result.get("error", "Failed to send email"))

@app.post("/send-bulk-daily-summary")
async def send_bulk_daily_summary_legacy(request: Request):
    """Legacy endpoint: /send-bulk-daily-summary -> /email/bulk-daily-summary"""
    from app.routes.email_ops import BulkDailySummaryRequest, generate_daily_summary_html
    from app.core.communications.email_service import EmailService
    from datetime import datetime
    import asyncio
    
    body = await request.json()
    
    # Map old request format
    bulk_request = BulkDailySummaryRequest(mfds=body.get("mfds", []))
    
    sent_count = 0
    failed_count = 0
    failed_mfds = []
    email_service = EmailService()
    loop = asyncio.get_event_loop()
    
    for mfd in bulk_request.mfds:
        try:
            mfd_email = mfd.get('email')
            mfd_name = mfd.get('name', 'MFD')
            summary_data = mfd.get('summaryData', {})
            
            if not mfd_email:
                failed_count += 1
                failed_mfds.append({"email": mfd_email, "error": "No email address"})
                continue
            
            html_content = generate_daily_summary_html(summary_data, mfd_name)
            subject = f"Daily Summary - {datetime.now().strftime('%d/%m/%Y')}"
            # EmailService.send_email is synchronous, run in executor
            result = await loop.run_in_executor(None, email_service.send_email, mfd_email, subject, html_content)
            
            if result.get("success"):
                sent_count += 1
            else:
                failed_count += 1
                failed_mfds.append({"email": mfd_email, "error": result.get("error", "Unknown error")})
        except Exception as e:
            failed_count += 1
            failed_mfds.append({"email": mfd.get('email', 'Unknown'), "error": str(e)})
    
    return JSONResponse(content={
        "success": True,
        "message": f"Bulk email completed: {sent_count} sent, {failed_count} failed",
        "sent": sent_count,
        "failed": failed_count,
        "total": len(bulk_request.mfds),
        "failed_mfds": failed_mfds
    })

@app.post("/send-email")
async def send_email_legacy(request: Request):
    """Legacy endpoint: /send-email for simple email sending"""
    from app.core.communications.email_service import EmailService
    import asyncio
    
    body = await request.json()
    to = body.get("to")
    subject = body.get("subject")
    html_content = body.get("html_content") or body.get("body", "")
    
    if not to or not subject:
        raise HTTPException(status_code=400, detail="Missing required fields: to, subject")
    
    email_service = EmailService()
    # EmailService.send_email is synchronous, run in executor
    loop = asyncio.get_event_loop()
    result = await loop.run_in_executor(None, email_service.send_email, to, subject, html_content)
    
    if result.get("success"):
        return JSONResponse(content={"success": True, "message": f"Email sent to {to}"})
    else:
        raise HTTPException(status_code=500, detail=result.get("error", "Failed to send email"))

if __name__ == "__main__":
    import uvicorn
    import sys
    import os
    
    # Add parent directory to path so imports work when running directly
    backend_dir = Path(__file__).parent.parent
    if str(backend_dir) not in sys.path:
        sys.path.insert(0, str(backend_dir))
    
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=settings.PORT,
        reload=settings.DEBUG,
    )
