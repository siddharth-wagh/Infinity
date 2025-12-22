"""
AMC & Fund Manager Meeting Recorder
Record, transcribe, and summarize meetings with fund houses
"""

import logging
import re
import uuid
import json
from datetime import datetime
from typing import Optional, List

from fastapi import APIRouter, HTTPException, Depends, UploadFile, File, Form, BackgroundTasks
from pydantic import BaseModel

from app.middleware.auth_middleware import get_current_user
from app.core.config import get_settings

import openai

logger = logging.getLogger(__name__)
settings = get_settings()

router = APIRouter()


# ============================================================================
# DATA MODELS
# ============================================================================

class CreateMeetingRequest(BaseModel):
    title: str
    amc_id: Optional[str] = None
    amc_name: Optional[str] = None
    fund_manager_name: Optional[str] = None
    fund_manager_designation: Optional[str] = None
    meeting_type: str = "general"
    meeting_date: str  # ISO format
    location: Optional[str] = None
    funds_discussed: Optional[List[str]] = None
    fund_categories: Optional[List[str]] = None
    tags: Optional[List[str]] = None


class UpdateMeetingRequest(BaseModel):
    title: Optional[str] = None
    summary: Optional[str] = None
    key_points: Optional[List[str]] = None
    action_items: Optional[List[dict]] = None
    is_starred: Optional[bool] = None
    tags: Optional[List[str]] = None


class MeetingSummaryResponse(BaseModel):
    summary: str
    key_points: List[str]
    fund_insights: List[dict]
    action_items: List[dict]
    discussed_topics: List[str]


# ============================================================================
# AI SUMMARIZATION
# ============================================================================

async def generate_meeting_summary(transcript: str, meeting_context: dict) -> dict:
    """Generate AI summary from meeting transcript"""
    
    client = openai.AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    
    amc_name = meeting_context.get('amc_name', 'Unknown AMC')
    fund_manager = meeting_context.get('fund_manager_name', 'Fund Manager')
    meeting_type = meeting_context.get('meeting_type', 'general')
    
    response = await client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[
            {
                "role": "system",
                "content": f"""You are an expert financial analyst helping MFDs (Mutual Fund Distributors) summarize meetings with AMCs.

MEETING CONTEXT:
- AMC: {amc_name}
- Fund Manager: {fund_manager}
- Meeting Type: {meeting_type}

Analyze the transcript and extract:
1. SUMMARY: A concise 2-3 paragraph summary of the meeting
2. KEY POINTS: 5-10 important takeaways (bullet points)
3. FUND INSIGHTS: Specific insights about funds discussed (fund name, outlook, recommendation)
4. ACTION ITEMS: Follow-up actions for the MFD (what, when, priority)
5. DISCUSSED TOPICS: List of topics/themes covered

Focus on:
- Market outlook and views shared
- Fund performance insights
- Investment strategy recommendations
- New fund launches or changes
- Sector/theme preferences
- Any specific client-relevant information

Output as JSON:
{{
    "summary": "...",
    "key_points": ["point 1", "point 2", ...],
    "fund_insights": [
        {{"fund_name": "...", "insight": "...", "outlook": "positive/neutral/negative", "recommendation": "..."}}
    ],
    "action_items": [
        {{"action": "...", "priority": "high/medium/low", "due": "...", "notes": "..."}}
    ],
    "discussed_topics": ["topic1", "topic2", ...]
}}"""
            },
            {
                "role": "user",
                "content": f"Analyze this meeting transcript:\n\n{transcript}"
            }
        ],
        max_tokens=3000,
        temperature=0.3,
        response_format={"type": "json_object"}
    )
    
    try:
        result = json.loads(response.choices[0].message.content)
        return result
    except Exception as e:
        logger.error(f"Error parsing AI response: {e}")
        return {
            "summary": "Unable to generate summary. Please review the transcript manually.",
            "key_points": [],
            "fund_insights": [],
            "action_items": [],
            "discussed_topics": []
        }


async def transcribe_audio(audio_data: bytes, filename: str) -> str:
    """Transcribe audio using OpenAI Whisper"""
    
    client = openai.AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    
    # Create a file-like object
    import io
    audio_file = io.BytesIO(audio_data)
    audio_file.name = filename
    
    try:
        response = await client.audio.transcriptions.create(
            model="whisper-1",
            file=audio_file,
            language="en",
            response_format="text"
        )
        return response
    except Exception as e:
        logger.error(f"Transcription error: {e}")
        raise HTTPException(status_code=500, detail=f"Transcription failed: {str(e)}")


# ============================================================================
# API ENDPOINTS
# ============================================================================

@router.get("/amcs")
async def get_amc_list(
    current_user: dict = Depends(get_current_user)
):
    """Get list of AMCs"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    result = supabase.table('amc_master') \
        .select('*') \
        .order('name') \
        .execute()
    
    return result.data


@router.post("/meetings")
async def create_meeting(
    request: CreateMeetingRequest,
    current_user: dict = Depends(get_current_user)
):
    """Create a new meeting record"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    data = {
        'mfd_user_id': current_user['id'],
        'title': request.title,
        'amc_id': request.amc_id,
        'amc_name': request.amc_name,
        'fund_manager_name': request.fund_manager_name,
        'fund_manager_designation': request.fund_manager_designation,
        'meeting_type': request.meeting_type,
        'meeting_date': request.meeting_date,
        'location': request.location,
        'funds_discussed': request.funds_discussed or [],
        'fund_categories': request.fund_categories or [],
        'tags': request.tags or [],
        'source': 'manual',
    }
    
    result = supabase.table('amc_meetings').insert(data).select().single().execute()
    
    return result.data


@router.get("/meetings")
async def get_meetings(
    amc_id: Optional[str] = None,
    meeting_type: Optional[str] = None,
    search: Optional[str] = None,
    starred_only: bool = False,
    limit: int = 50,
    offset: int = 0,
    current_user: dict = Depends(get_current_user)
):
    """Get user's meetings with filters"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    query = supabase.table('amc_meetings') \
        .select('*, amc:amc_id(name, short_name)') \
        .eq('mfd_user_id', current_user['id'])
    
    if amc_id:
        query = query.eq('amc_id', amc_id)
    
    if meeting_type:
        query = query.eq('meeting_type', meeting_type)
    
    if starred_only:
        query = query.eq('is_starred', True)
    
    if search:
        query = query.or_(f'title.ilike.%{search}%,summary.ilike.%{search}%,amc_name.ilike.%{search}%')
    
    result = query.order('meeting_date', desc=True) \
        .range(offset, offset + limit - 1) \
        .execute()
    
    return result.data


@router.get("/meetings/{meeting_id}")
async def get_meeting(
    meeting_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Get a specific meeting with all details"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    meeting = supabase.table('amc_meetings') \
        .select('*, amc:amc_id(*)') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    # Get attachments
    attachments = supabase.table('amc_meeting_attachments') \
        .select('*') \
        .eq('meeting_id', meeting_id) \
        .execute()
    
    # Get notes
    notes = supabase.table('amc_meeting_notes') \
        .select('*') \
        .eq('meeting_id', meeting_id) \
        .order('created_at') \
        .execute()
    
    return {
        **meeting.data,
        'attachments': attachments.data,
        'notes': notes.data
    }


@router.patch("/meetings/{meeting_id}")
async def update_meeting(
    meeting_id: str,
    request: UpdateMeetingRequest,
    current_user: dict = Depends(get_current_user)
):
    """Update a meeting"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    data = {k: v for k, v in request.dict().items() if v is not None}
    
    if 'key_points' in data:
        data['key_points'] = json.dumps(data['key_points'])
    if 'action_items' in data:
        data['action_items'] = json.dumps(data['action_items'])
    
    result = supabase.table('amc_meetings') \
        .update(data) \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .select() \
        .single() \
        .execute()
    
    return result.data


@router.delete("/meetings/{meeting_id}")
async def delete_meeting(
    meeting_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Delete a meeting"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    supabase.table('amc_meetings') \
        .delete() \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .execute()
    
    return {"success": True}


@router.post("/meetings/{meeting_id}/record")
async def upload_recording(
    meeting_id: str,
    background_tasks: BackgroundTasks,
    audio: UploadFile = File(...),
    current_user: dict = Depends(get_current_user)
):
    """Upload and process meeting recording"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Verify meeting exists
    meeting = supabase.table('amc_meetings') \
        .select('*') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    # Read audio
    audio_data = await audio.read()
    
    if len(audio_data) > 50 * 1024 * 1024:  # 50MB limit
        raise HTTPException(status_code=400, detail="Audio file too large (max 50MB)")
    
    logger.info(f"Processing recording for meeting {meeting_id}")
    
    # Transcribe
    transcript = await transcribe_audio(audio_data, audio.filename)
    
    # Generate summary
    meeting_context = {
        'amc_name': meeting.data.get('amc_name'),
        'fund_manager_name': meeting.data.get('fund_manager_name'),
        'meeting_type': meeting.data.get('meeting_type'),
    }
    
    summary_data = await generate_meeting_summary(transcript, meeting_context)
    
    # Update meeting
    update_data = {
        'raw_transcript': transcript,
        'summary': summary_data.get('summary', ''),
        'key_points': summary_data.get('key_points', []),
        'fund_insights': summary_data.get('fund_insights', []),
        'action_items': summary_data.get('action_items', []),
        'source': 'recording',
    }
    
    result = supabase.table('amc_meetings') \
        .update(update_data) \
        .eq('id', meeting_id) \
        .select() \
        .single() \
        .execute()
    
    return {
        'success': True,
        'meeting': result.data,
        'transcript_length': len(transcript),
        'key_points_count': len(summary_data.get('key_points', [])),
        'action_items_count': len(summary_data.get('action_items', []))
    }


@router.post("/meetings/{meeting_id}/transcript")
async def add_transcript(
    meeting_id: str,
    transcript: str = Form(...),
    current_user: dict = Depends(get_current_user)
):
    """Add transcript manually and generate summary"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Verify meeting exists
    meeting = supabase.table('amc_meetings') \
        .select('*') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    # Generate summary
    meeting_context = {
        'amc_name': meeting.data.get('amc_name'),
        'fund_manager_name': meeting.data.get('fund_manager_name'),
        'meeting_type': meeting.data.get('meeting_type'),
    }
    
    summary_data = await generate_meeting_summary(transcript, meeting_context)
    
    # Update meeting
    update_data = {
        'raw_transcript': transcript,
        'summary': summary_data.get('summary', ''),
        'key_points': summary_data.get('key_points', []),
        'fund_insights': summary_data.get('fund_insights', []),
        'action_items': summary_data.get('action_items', []),
        'source': 'manual',
    }
    
    result = supabase.table('amc_meetings') \
        .update(update_data) \
        .eq('id', meeting_id) \
        .select() \
        .single() \
        .execute()
    
    return result.data


@router.post("/meetings/{meeting_id}/regenerate-summary")
async def regenerate_summary(
    meeting_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Regenerate summary from existing transcript"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    meeting = supabase.table('amc_meetings') \
        .select('*') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    transcript = meeting.data.get('raw_transcript')
    if not transcript:
        raise HTTPException(status_code=400, detail="No transcript available")
    
    meeting_context = {
        'amc_name': meeting.data.get('amc_name'),
        'fund_manager_name': meeting.data.get('fund_manager_name'),
        'meeting_type': meeting.data.get('meeting_type'),
    }
    
    summary_data = await generate_meeting_summary(transcript, meeting_context)
    
    update_data = {
        'summary': summary_data.get('summary', ''),
        'key_points': summary_data.get('key_points', []),
        'fund_insights': summary_data.get('fund_insights', []),
        'action_items': summary_data.get('action_items', []),
    }
    
    result = supabase.table('amc_meetings') \
        .update(update_data) \
        .eq('id', meeting_id) \
        .select() \
        .single() \
        .execute()
    
    return result.data


@router.post("/meetings/{meeting_id}/notes")
async def add_note(
    meeting_id: str,
    content: str = Form(...),
    note_type: str = Form("general"),
    current_user: dict = Depends(get_current_user)
):
    """Add a note to a meeting"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Verify meeting exists
    meeting = supabase.table('amc_meetings') \
        .select('id') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    result = supabase.table('amc_meeting_notes').insert({
        'meeting_id': meeting_id,
        'content': content,
        'note_type': note_type,
    }).select().single().execute()
    
    return result.data


@router.post("/meetings/{meeting_id}/star")
async def toggle_star(
    meeting_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Toggle star status on a meeting"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    meeting = supabase.table('amc_meetings') \
        .select('is_starred') \
        .eq('id', meeting_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not meeting.data:
        raise HTTPException(status_code=404, detail="Meeting not found")
    
    new_status = not meeting.data.get('is_starred', False)
    
    result = supabase.table('amc_meetings') \
        .update({'is_starred': new_status}) \
        .eq('id', meeting_id) \
        .select() \
        .single() \
        .execute()
    
    return {'is_starred': new_status}


@router.get("/stats")
async def get_meeting_stats(
    current_user: dict = Depends(get_current_user)
):
    """Get meeting statistics"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    meetings = supabase.table('amc_meetings') \
        .select('id, amc_name, meeting_type, meeting_date') \
        .eq('mfd_user_id', current_user['id']) \
        .execute()
    
    data = meetings.data
    
    # Calculate stats
    total = len(data)
    by_type = {}
    by_amc = {}
    
    for m in data:
        mt = m.get('meeting_type', 'general')
        by_type[mt] = by_type.get(mt, 0) + 1
        
        amc = m.get('amc_name', 'Unknown')
        by_amc[amc] = by_amc.get(amc, 0) + 1
    
    return {
        'total_meetings': total,
        'by_type': by_type,
        'by_amc': dict(sorted(by_amc.items(), key=lambda x: x[1], reverse=True)[:10]),
    }











