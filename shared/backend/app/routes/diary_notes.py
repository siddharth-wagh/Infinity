"""
Diary Notes Digitizer - OCR + AI Insights
Converts physical diary photos/video into digital transcriptions with smart insights
"""

import logging
import base64
import re
import uuid
from datetime import datetime
from typing import List, Optional

from fastapi import APIRouter, HTTPException, Depends, UploadFile, File, Form
from pydantic import BaseModel

from app.middleware.auth_middleware import get_current_user
from app.core.config import get_settings

import openai
import httpx

logger = logging.getLogger(__name__)
settings = get_settings()

router = APIRouter()


# ============================================================================
# DATA MODELS
# ============================================================================

class DiaryNoteInsight(BaseModel):
    """AI-generated insight from diary notes"""
    category: str  # "action_item", "follow_up", "observation", "reminder", "opportunity"
    priority: str  # "high", "medium", "low"
    title: str
    description: str
    suggested_action: Optional[str] = None
    related_client: Optional[str] = None
    due_date: Optional[str] = None


class DiaryNoteResponse(BaseModel):
    """Response from diary note processing"""
    id: str
    transcription: str
    cleaned_text: str  # Formatted and corrected text
    insights: List[DiaryNoteInsight]
    summary: str
    detected_clients: List[str]
    detected_dates: List[str]
    detected_amounts: List[str]
    image_count: int
    processed_at: str
    confidence_score: float  # 0-1 OCR confidence


class DiaryNoteHistoryItem(BaseModel):
    """Historical diary note entry"""
    id: str
    title: str
    summary: str
    transcription: str
    insights_count: int
    image_count: int
    created_at: str


# ============================================================================
# CORE OCR + AI PROCESSING
# ============================================================================

async def extract_text_from_images(image_data_list: List[bytes]) -> tuple[str, float]:
    """
    Extract text from multiple images using OpenAI's GPT-4 Vision
    Returns: (extracted_text, confidence_score)
    """
    if not image_data_list:
        return "", 0.0
    
    client = openai.AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    
    all_text = []
    total_confidence = 0.0
    
    for i, image_bytes in enumerate(image_data_list):
        try:
            # Convert to base64
            base64_image = base64.b64encode(image_bytes).decode('utf-8')
            
            # Use GPT-4 Vision for OCR
            response = await client.chat.completions.create(
                model="gpt-4o",
                messages=[
                    {
                        "role": "system",
                        "content": """You are an expert OCR system specialized in reading handwritten diary notes, meeting notes, and financial advisor journals.

CRITICAL INSTRUCTIONS:
1. Extract ALL text exactly as written, maintaining structure
2. Preserve line breaks and paragraph structure
3. For unclear text, use [unclear] marker
4. Recognize common abbreviations: SIP, MF, AUM, FD, PPF, NPS, ELSS, etc.
5. Detect and preserve:
   - Client names
   - Amounts (₹, Lakhs, Cr, K)
   - Dates (any format)
   - Phone numbers
   - Action items (marked with ✓, *, -, or numbered)
6. Rate your confidence 0-100% at the end

Output format:
---TRANSCRIPTION---
[exact text extracted]
---CONFIDENCE---
[number 0-100]"""
                    },
                    {
                        "role": "user",
                        "content": [
                            {
                                "type": "text",
                                "text": f"Extract all handwritten text from this diary page (image {i+1} of {len(image_data_list)}). Be thorough and accurate."
                            },
                            {
                                "type": "image_url",
                                "image_url": {
                                    "url": f"data:image/jpeg;base64,{base64_image}",
                                    "detail": "high"
                                }
                            }
                        ]
                    }
                ],
                max_tokens=4000,
                temperature=0.1  # Low temperature for accuracy
            )
            
            result = response.choices[0].message.content
            
            # Parse transcription and confidence
            if "---TRANSCRIPTION---" in result and "---CONFIDENCE---" in result:
                parts = result.split("---CONFIDENCE---")
                text_part = parts[0].replace("---TRANSCRIPTION---", "").strip()
                confidence_part = parts[1].strip() if len(parts) > 1 else "70"
                
                try:
                    confidence = float(re.search(r'\d+', confidence_part).group()) / 100.0
                except:
                    confidence = 0.7
                
                all_text.append(f"--- Page {i+1} ---\n{text_part}")
                total_confidence += confidence
            else:
                all_text.append(f"--- Page {i+1} ---\n{result}")
                total_confidence += 0.7
                
        except Exception as e:
            logger.error(f"OCR error for image {i+1}: {e}")
            all_text.append(f"--- Page {i+1} ---\n[Error extracting text: {str(e)}]")
            total_confidence += 0.3
    
    combined_text = "\n\n".join(all_text)
    avg_confidence = total_confidence / len(image_data_list) if image_data_list else 0.0
    
    return combined_text, avg_confidence


async def generate_insights_from_text(transcription: str, mfd_user_id: str) -> dict:
    """
    Analyze transcribed diary notes and generate AI insights
    Returns: dict with insights, summary, detected entities
    """
    client = openai.AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    
    today = datetime.now().strftime("%Y-%m-%d")
    
    response = await client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[
            {
                "role": "system",
                "content": f"""You are Shardul AI, an intelligent assistant for financial advisors (MFDs).
Analyze the transcribed diary notes and extract actionable insights.

TODAY'S DATE: {today}

Your task:
1. CLEAN & FORMAT the raw OCR text into proper readable format
2. SUMMARIZE the key points (2-3 sentences)
3. DETECT all client names mentioned
4. DETECT all dates (convert relative dates to actual dates)
5. DETECT all monetary amounts
6. GENERATE actionable insights with priorities

INSIGHT CATEGORIES:
- action_item: Tasks that need to be done
- follow_up: Client follow-ups needed
- reminder: Important dates/events to remember
- opportunity: Business/investment opportunities
- observation: General notes/observations

PRIORITY LEVELS:
- high: Time-sensitive or high-value (>5L investment, urgent meetings)
- medium: Important but not urgent
- low: Nice to have, general notes

Output as JSON:
{{
    "cleaned_text": "formatted and corrected version of the text",
    "summary": "2-3 sentence summary",
    "detected_clients": ["Client1", "Client2"],
    "detected_dates": ["2025-01-15", "Next Monday → 2025-12-09"],
    "detected_amounts": ["₹5,00,000", "10 Lakhs SIP"],
    "insights": [
        {{
            "category": "follow_up",
            "priority": "high",
            "title": "Call Mr. Sharma about SIP increase",
            "description": "Client mentioned interest in increasing monthly SIP from 10K to 25K",
            "suggested_action": "Schedule call for tomorrow morning",
            "related_client": "Mr. Sharma",
            "due_date": "2025-12-05"
        }}
    ]
}}"""
            },
            {
                "role": "user",
                "content": f"Analyze these diary notes:\n\n{transcription}"
            }
        ],
        max_tokens=3000,
        temperature=0.3,
        response_format={"type": "json_object"}
    )
    
    try:
        import json
        result = json.loads(response.choices[0].message.content)
        return result
    except Exception as e:
        logger.error(f"Error parsing insights JSON: {e}")
        return {
            "cleaned_text": transcription,
            "summary": "Unable to generate summary. Please review the transcription manually.",
            "detected_clients": [],
            "detected_dates": [],
            "detected_amounts": [],
            "insights": []
        }


async def save_diary_note_to_db(
    mfd_user_id: str,
    transcription: str,
    cleaned_text: str,
    summary: str,
    insights: list,
    detected_clients: list,
    detected_dates: list,
    detected_amounts: list,
    image_count: int,
    confidence_score: float,
    image_urls: list = None
) -> str:
    """Save diary note to Supabase database"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    note_id = str(uuid.uuid4())
    
    data = {
        "id": note_id,
        "mfd_user_id": mfd_user_id,
        "transcription": transcription,
        "cleaned_text": cleaned_text,
        "summary": summary,
        "insights": insights,
        "detected_clients": detected_clients,
        "detected_dates": detected_dates,
        "detected_amounts": detected_amounts,
        "image_count": image_count,
        "confidence_score": confidence_score,
        "image_urls": image_urls or [],
        "created_at": datetime.utcnow().isoformat(),
    }
    
    try:
        result = supabase.table("diary_notes").insert(data).execute()
        logger.info(f"Saved diary note {note_id} for user {mfd_user_id}")
        return note_id
    except Exception as e:
        logger.error(f"Error saving diary note: {e}")
        # Return ID anyway, note is processed even if save fails
        return note_id


# ============================================================================
# API ENDPOINTS
# ============================================================================

@router.post("/process", response_model=DiaryNoteResponse)
async def process_diary_notes(
    images: List[UploadFile] = File(..., description="Diary page images (JPEG/PNG)"),
    title: Optional[str] = Form(None, description="Optional title for the diary entry"),
    current_user: dict = Depends(get_current_user)
):
    """
    Process diary note images with OCR and AI insights
    
    - Accepts multiple images (pages of a diary)
    - Extracts text using GPT-4 Vision OCR
    - Generates AI insights, summaries, and action items
    - Saves to database for history
    
    Returns transcription, cleaned text, and actionable insights.
    """
    if not images:
        raise HTTPException(status_code=400, detail="At least one image is required")
    
    if len(images) > 10:
        raise HTTPException(status_code=400, detail="Maximum 10 images allowed per request")
    
    mfd_user_id = current_user.get('id')
    if not mfd_user_id:
        raise HTTPException(status_code=401, detail="User authentication required")
    
    logger.info(f"Processing {len(images)} diary images for user {mfd_user_id}")
    
    try:
        # Read all images
        image_data_list = []
        for img in images:
            content = await img.read()
            if len(content) > 10 * 1024 * 1024:  # 10MB limit per image
                raise HTTPException(status_code=400, detail=f"Image {img.filename} exceeds 10MB limit")
            image_data_list.append(content)
        
        # Step 1: OCR - Extract text from images
        transcription, confidence = await extract_text_from_images(image_data_list)
        
        if not transcription.strip():
            raise HTTPException(status_code=422, detail="Could not extract any text from images. Please ensure images are clear and contain readable text.")
        
        # Step 2: AI - Generate insights
        analysis = await generate_insights_from_text(transcription, mfd_user_id)
        
        # Step 3: Save to database
        note_id = await save_diary_note_to_db(
            mfd_user_id=mfd_user_id,
            transcription=transcription,
            cleaned_text=analysis.get("cleaned_text", transcription),
            summary=analysis.get("summary", ""),
            insights=analysis.get("insights", []),
            detected_clients=analysis.get("detected_clients", []),
            detected_dates=analysis.get("detected_dates", []),
            detected_amounts=analysis.get("detected_amounts", []),
            image_count=len(images),
            confidence_score=confidence
        )
        
        # Build response
        insights = [
            DiaryNoteInsight(
                category=ins.get("category", "observation"),
                priority=ins.get("priority", "medium"),
                title=ins.get("title", ""),
                description=ins.get("description", ""),
                suggested_action=ins.get("suggested_action"),
                related_client=ins.get("related_client"),
                due_date=ins.get("due_date")
            )
            for ins in analysis.get("insights", [])
        ]
        
        return DiaryNoteResponse(
            id=note_id,
            transcription=transcription,
            cleaned_text=analysis.get("cleaned_text", transcription),
            insights=insights,
            summary=analysis.get("summary", ""),
            detected_clients=analysis.get("detected_clients", []),
            detected_dates=analysis.get("detected_dates", []),
            detected_amounts=analysis.get("detected_amounts", []),
            image_count=len(images),
            processed_at=datetime.utcnow().isoformat(),
            confidence_score=confidence
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error processing diary notes: {e}")
        raise HTTPException(status_code=500, detail=f"Error processing diary notes: {str(e)}")


@router.get("/history", response_model=List[DiaryNoteHistoryItem])
async def get_diary_notes_history(
    limit: int = 50,
    current_user: dict = Depends(get_current_user)
):
    """
    Get history of processed diary notes for the current user
    """
    from supabase import create_client
    
    mfd_user_id = current_user.get('id')
    if not mfd_user_id:
        raise HTTPException(status_code=401, detail="User authentication required")
    
    try:
        supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
        
        result = supabase.table("diary_notes") \
            .select("id, summary, transcription, insights, image_count, created_at") \
            .eq("mfd_user_id", mfd_user_id) \
            .order("created_at", desc=True) \
            .limit(limit) \
            .execute()
        
        history = []
        for note in result.data:
            # Generate title from first line of transcription or summary
            first_line = note.get("transcription", "")[:50].split("\n")[0]
            title = first_line if first_line else note.get("summary", "Diary Note")[:50]
            
            history.append(DiaryNoteHistoryItem(
                id=note["id"],
                title=title,
                summary=note.get("summary", ""),
                transcription=note.get("transcription", ""),
                insights_count=len(note.get("insights", [])),
                image_count=note.get("image_count", 0),
                created_at=note.get("created_at", "")
            ))
        
        return history
        
    except Exception as e:
        logger.error(f"Error fetching diary history: {e}")
        raise HTTPException(status_code=500, detail=f"Error fetching history: {str(e)}")


@router.get("/{note_id}", response_model=DiaryNoteResponse)
async def get_diary_note(
    note_id: str,
    current_user: dict = Depends(get_current_user)
):
    """
    Get a specific diary note by ID
    """
    from supabase import create_client
    
    mfd_user_id = current_user.get('id')
    if not mfd_user_id:
        raise HTTPException(status_code=401, detail="User authentication required")
    
    try:
        supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
        
        result = supabase.table("diary_notes") \
            .select("*") \
            .eq("id", note_id) \
            .eq("mfd_user_id", mfd_user_id) \
            .single() \
            .execute()
        
        if not result.data:
            raise HTTPException(status_code=404, detail="Diary note not found")
        
        note = result.data
        
        insights = [
            DiaryNoteInsight(**ins) for ins in note.get("insights", [])
        ]
        
        return DiaryNoteResponse(
            id=note["id"],
            transcription=note.get("transcription", ""),
            cleaned_text=note.get("cleaned_text", ""),
            insights=insights,
            summary=note.get("summary", ""),
            detected_clients=note.get("detected_clients", []),
            detected_dates=note.get("detected_dates", []),
            detected_amounts=note.get("detected_amounts", []),
            image_count=note.get("image_count", 0),
            processed_at=note.get("created_at", ""),
            confidence_score=note.get("confidence_score", 0.0)
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching diary note {note_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Error fetching diary note: {str(e)}")


@router.delete("/{note_id}")
async def delete_diary_note(
    note_id: str,
    current_user: dict = Depends(get_current_user)
):
    """
    Delete a diary note
    """
    from supabase import create_client
    
    mfd_user_id = current_user.get('id')
    if not mfd_user_id:
        raise HTTPException(status_code=401, detail="User authentication required")
    
    try:
        supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
        
        result = supabase.table("diary_notes") \
            .delete() \
            .eq("id", note_id) \
            .eq("mfd_user_id", mfd_user_id) \
            .execute()
        
        return {"success": True, "message": "Diary note deleted"}
        
    except Exception as e:
        logger.error(f"Error deleting diary note {note_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Error deleting diary note: {str(e)}")


@router.post("/create-tasks")
async def create_tasks_from_insights(
    note_id: str = Form(...),
    insight_indices: List[int] = Form(...),
    current_user: dict = Depends(get_current_user)
):
    """
    Create tasks/touchpoints from selected diary note insights
    """
    from supabase import create_client
    
    mfd_user_id = current_user.get('id')
    if not mfd_user_id:
        raise HTTPException(status_code=401, detail="User authentication required")
    
    try:
        supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
        
        # Get the diary note
        result = supabase.table("diary_notes") \
            .select("insights") \
            .eq("id", note_id) \
            .eq("mfd_user_id", mfd_user_id) \
            .single() \
            .execute()
        
        if not result.data:
            raise HTTPException(status_code=404, detail="Diary note not found")
        
        insights = result.data.get("insights", [])
        created_tasks = []
        
        for idx in insight_indices:
            if 0 <= idx < len(insights):
                insight = insights[idx]
                
                # Determine task type based on category
                if insight.get("category") == "follow_up":
                    # Create a touchpoint
                    touchpoint_data = {
                        "id": str(uuid.uuid4())[:12],
                        "title": insight.get("title", "Follow-up from diary"),
                        "date": insight.get("due_date") or datetime.now().strftime("%Y-%m-%d"),
                        "notes": insight.get("description", ""),
                        "source": "DIARY_NOTES",
                        "assigned_mfd_user_id": mfd_user_id
                    }
                    supabase.table("touchpoints").insert(touchpoint_data).execute()
                    created_tasks.append({"type": "touchpoint", "id": touchpoint_data["id"], "title": touchpoint_data["title"]})
                else:
                    # Create a task
                    task_data = {
                        "id": str(uuid.uuid4())[:12],
                        "title": insight.get("title", "Task from diary"),
                        "description": insight.get("description", ""),
                        "due_date": insight.get("due_date") or datetime.now().strftime("%Y-%m-%d"),
                        "priority": insight.get("priority", "medium"),
                        "status": "pending",
                        "source": "DIARY_NOTES",
                        "assigned_mfd_user_id": mfd_user_id
                    }
                    supabase.table("tasks_new").insert(task_data).execute()
                    created_tasks.append({"type": "task", "id": task_data["id"], "title": task_data["title"]})
        
        return {"success": True, "created": created_tasks}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating tasks from insights: {e}")
        raise HTTPException(status_code=500, detail=f"Error creating tasks: {str(e)}")











