"""
WhatsApp Onboarding System
Collect client information through conversational WhatsApp forms
"""

import logging
import re
import uuid
import json
from datetime import datetime, timedelta
from typing import Optional, List, Dict, Any

from fastapi import APIRouter, HTTPException, Depends, Request, BackgroundTasks
from pydantic import BaseModel

from app.middleware.auth_middleware import get_current_user
from app.core.config import get_settings

logger = logging.getLogger(__name__)
settings = get_settings()

router = APIRouter()


# ============================================================================
# DATA MODELS
# ============================================================================

class OnboardingQuestion(BaseModel):
    id: str
    question: str
    type: str  # 'text', 'phone', 'email', 'date', 'number', 'choice'
    required: bool = True
    options: Optional[List[str]] = None
    validation: Optional[str] = None
    condition: Optional[Dict[str, Any]] = None


class OnboardingTemplate(BaseModel):
    id: str
    name: str
    slug: str
    description: Optional[str]
    category: str
    questions: List[OnboardingQuestion]
    welcome_message: str
    completion_message: str
    estimated_time_minutes: int


class CreateLinkRequest(BaseModel):
    template_id: str
    name: Optional[str] = None
    pre_filled_greeting: Optional[str] = None
    expires_at: Optional[str] = None  # ISO date


class CreateSessionRequest(BaseModel):
    template_id: str
    phone_number: Optional[str] = None
    custom_greeting: Optional[str] = None


class WebhookMessage(BaseModel):
    phone_number: str
    message: str
    message_id: Optional[str] = None
    timestamp: Optional[str] = None


class ImportSessionRequest(BaseModel):
    session_id: str


# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def generate_session_code() -> str:
    """Generate a short, readable session code"""
    import random
    chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    return ''.join(random.choices(chars, k=8))


def generate_link_code() -> str:
    """Generate a short link code"""
    import random
    chars = 'abcdefghjkmnpqrstuvwxyz23456789'
    return ''.join(random.choices(chars, k=6))


def validate_response(value: str, question: OnboardingQuestion) -> tuple[bool, str]:
    """Validate a response based on question type and validation rules"""
    
    if not value.strip() and question.required:
        return False, "This field is required. Please provide a response."
    
    if not value.strip():
        return True, value.strip()
    
    value = value.strip()
    
    # Type-specific validation
    if question.type == 'phone':
        # Clean phone number
        phone = re.sub(r'[^\d]', '', value)
        if len(phone) == 10:
            phone = '91' + phone
        if len(phone) != 12 or not phone.startswith('91'):
            return False, "Please enter a valid 10-digit mobile number"
        return True, phone
    
    elif question.type == 'email':
        email_pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
        if not re.match(email_pattern, value):
            return False, "Please enter a valid email address"
        return True, value.lower()
    
    elif question.type == 'date':
        # Try to parse various date formats
        for fmt in ['%d/%m/%Y', '%d-%m-%Y', '%Y-%m-%d', '%d %b %Y']:
            try:
                dt = datetime.strptime(value, fmt)
                return True, dt.strftime('%Y-%m-%d')
            except ValueError:
                continue
        return False, "Please enter date in DD/MM/YYYY format"
    
    elif question.type == 'number':
        # Extract number from text (handle "5 lakhs", "50000", etc.)
        cleaned = re.sub(r'[^\d.]', '', value)
        try:
            num = float(cleaned)
            return True, str(num)
        except ValueError:
            return False, "Please enter a valid number"
    
    elif question.type == 'choice':
        # Check if response matches one of the options
        if question.options:
            for i, opt in enumerate(question.options):
                # Match by number or text
                if value == str(i + 1) or value.lower() == opt.lower():
                    return True, opt
            return False, f"Please choose from: {', '.join(question.options)}"
    
    # Custom validation rules
    if question.validation == 'pan':
        pan_pattern = r'^[A-Z]{5}[0-9]{4}[A-Z]$'
        if not re.match(pan_pattern, value.upper()):
            return False, "Please enter a valid PAN number (e.g., ABCDE1234F)"
        return True, value.upper()
    
    elif question.validation == 'name':
        if len(value) < 2 or not re.match(r'^[a-zA-Z\s\.]+$', value):
            return False, "Please enter a valid name"
        return True, value.title()
    
    return True, value


def format_question_message(question: OnboardingQuestion, index: int, total: int) -> str:
    """Format a question for WhatsApp display"""
    progress = f"📝 Question {index + 1}/{total}\n\n"
    msg = progress + question.question
    
    if question.type == 'choice' and question.options:
        msg += "\n\nOptions:"
        for i, opt in enumerate(question.options):
            msg += f"\n{i + 1}. {opt}"
        msg += "\n\n(Reply with number or option text)"
    
    if not question.required:
        msg += "\n\n(Optional - type 'skip' to skip)"
    
    return msg


async def send_whatsapp_message(phone: str, message: str, session_id: str = None):
    """Send a WhatsApp message using Twilio or similar service"""
    # This is a placeholder - integrate with your WhatsApp provider
    # Options: Twilio, WhatsApp Business API, Gupshup, etc.
    
    logger.info(f"Sending WhatsApp to {phone}: {message[:100]}...")
    
    # Log the message
    if session_id:
        from supabase import create_client
        supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
        
        await supabase.table('wa_message_log').insert({
            'session_id': session_id,
            'direction': 'outbound',
            'phone_number': phone,
            'message_content': message,
            'message_type': 'text',
        }).execute()
    
    # TODO: Integrate with WhatsApp provider
    # Example with Twilio:
    # from twilio.rest import Client
    # client = Client(settings.TWILIO_SID, settings.TWILIO_AUTH)
    # client.messages.create(
    #     body=message,
    #     from_=f'whatsapp:{settings.TWILIO_WHATSAPP_NUMBER}',
    #     to=f'whatsapp:+{phone}'
    # )
    
    return True


# ============================================================================
# API ENDPOINTS
# ============================================================================

@router.get("/templates")
async def get_templates(
    category: Optional[str] = None,
    current_user: dict = Depends(get_current_user)
):
    """Get available onboarding templates"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    query = supabase.table('wa_onboarding_templates').select('*')
    
    # Get system templates + user's custom templates
    query = query.or_(f'is_system_template.eq.true,mfd_user_id.eq.{current_user["id"]}')
    query = query.eq('is_active', True)
    
    if category:
        query = query.eq('category', category)
    
    result = query.order('is_system_template', desc=True).execute()
    
    return result.data


@router.get("/templates/{template_id}")
async def get_template(
    template_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Get a specific template with questions"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    result = supabase.table('wa_onboarding_templates') \
        .select('*') \
        .eq('id', template_id) \
        .single() \
        .execute()
    
    if not result.data:
        raise HTTPException(status_code=404, detail="Template not found")
    
    return result.data


@router.post("/links")
async def create_onboarding_link(
    request: CreateLinkRequest,
    current_user: dict = Depends(get_current_user)
):
    """Create a shareable onboarding link"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Verify template exists
    template = supabase.table('wa_onboarding_templates') \
        .select('name') \
        .eq('id', request.template_id) \
        .single() \
        .execute()
    
    if not template.data:
        raise HTTPException(status_code=404, detail="Template not found")
    
    link_code = generate_link_code()
    
    data = {
        'mfd_user_id': current_user['id'],
        'template_id': request.template_id,
        'link_code': link_code,
        'name': request.name or f"Link for {template.data['name']}",
        'pre_filled_greeting': request.pre_filled_greeting,
        'expires_at': request.expires_at,
    }
    
    result = supabase.table('wa_onboarding_links').insert(data).select().single().execute()
    
    # Generate the shareable link
    # This opens WhatsApp with a pre-filled message
    base_url = "https://wa.me"  # Or your custom domain
    wa_number = settings.WHATSAPP_BUSINESS_NUMBER if hasattr(settings, 'WHATSAPP_BUSINESS_NUMBER') else "919876543210"
    greeting = request.pre_filled_greeting or f"Hi! I want to fill out the {template.data['name']} form."
    
    whatsapp_link = f"{base_url}/{wa_number}?text={greeting}%20%5BCODE:{link_code}%5D"
    
    return {
        **result.data,
        'whatsapp_link': whatsapp_link,
        'short_code': link_code,
    }


@router.get("/links")
async def get_onboarding_links(
    current_user: dict = Depends(get_current_user)
):
    """Get all onboarding links for the user"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    result = supabase.table('wa_onboarding_links') \
        .select('*, template:template_id(name, category)') \
        .eq('mfd_user_id', current_user['id']) \
        .order('created_at', desc=True) \
        .execute()
    
    return result.data


@router.post("/sessions")
async def create_session(
    request: CreateSessionRequest,
    background_tasks: BackgroundTasks,
    current_user: dict = Depends(get_current_user)
):
    """Create a new onboarding session and optionally start it"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Get template
    template = supabase.table('wa_onboarding_templates') \
        .select('*') \
        .eq('id', request.template_id) \
        .single() \
        .execute()
    
    if not template.data:
        raise HTTPException(status_code=404, detail="Template not found")
    
    session_code = generate_session_code()
    
    data = {
        'mfd_user_id': current_user['id'],
        'template_id': request.template_id,
        'session_code': session_code,
        'phone_number': request.phone_number,
        'custom_greeting': request.custom_greeting,
        'status': 'pending',
    }
    
    result = supabase.table('wa_onboarding_sessions').insert(data).select().single().execute()
    
    # If phone number provided, send welcome message
    if request.phone_number:
        greeting = request.custom_greeting or template.data['welcome_message']
        background_tasks.add_task(
            send_whatsapp_message,
            request.phone_number,
            greeting,
            result.data['id']
        )
    
    return result.data


@router.get("/sessions")
async def get_sessions(
    status: Optional[str] = None,
    limit: int = 50,
    current_user: dict = Depends(get_current_user)
):
    """Get onboarding sessions for the user"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    query = supabase.table('wa_onboarding_sessions') \
        .select('*, template:template_id(name, category, questions)') \
        .eq('mfd_user_id', current_user['id'])
    
    if status:
        query = query.eq('status', status)
    
    result = query.order('created_at', desc=True).limit(limit).execute()
    
    return result.data


@router.get("/sessions/{session_id}")
async def get_session(
    session_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Get a specific session with all details"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    result = supabase.table('wa_onboarding_sessions') \
        .select('*, template:template_id(*)') \
        .eq('id', session_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not result.data:
        raise HTTPException(status_code=404, detail="Session not found")
    
    # Get message log
    messages = supabase.table('wa_message_log') \
        .select('*') \
        .eq('session_id', session_id) \
        .order('created_at') \
        .execute()
    
    return {
        **result.data,
        'messages': messages.data
    }


@router.post("/sessions/{session_id}/import")
async def import_session_to_client(
    session_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Import a completed session as a new client"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Get session
    session = supabase.table('wa_onboarding_sessions') \
        .select('*, template:template_id(*)') \
        .eq('id', session_id) \
        .eq('mfd_user_id', current_user['id']) \
        .single() \
        .execute()
    
    if not session.data:
        raise HTTPException(status_code=404, detail="Session not found")
    
    if session.data['status'] != 'completed':
        raise HTTPException(status_code=400, detail="Session is not completed yet")
    
    responses = session.data.get('responses', {})
    
    # Map responses to client fields
    client_data = {
        'assigned_mfd_user_id': current_user['id'],
        'name': responses.get('name', session.data.get('respondent_name', 'Unknown')),
        'phone': responses.get('phone'),
        'email': responses.get('email'),
        'pan_number': responses.get('pan'),
        'date_of_birth': responses.get('dob'),
        'occupation': responses.get('occupation'),
        'city': responses.get('city'),
        'source': 'WHATSAPP_ONBOARDING',
        'notes': f"Imported from WhatsApp onboarding on {datetime.now().strftime('%Y-%m-%d')}",
    }
    
    # Clean None values
    client_data = {k: v for k, v in client_data.items() if v is not None}
    
    # Create client
    client = supabase.table('clients').insert(client_data).select().single().execute()
    
    # Update session as imported
    supabase.table('wa_onboarding_sessions').update({
        'status': 'imported',
        'imported_at': datetime.utcnow().isoformat(),
        'imported_client_id': client.data['id'],
    }).eq('id', session_id).execute()
    
    return {
        'success': True,
        'client_id': client.data['id'],
        'client_name': client.data['name'],
        'message': f"Successfully imported {client.data['name']} as a new client"
    }


@router.post("/webhook")
async def whatsapp_webhook(
    request: Request,
    background_tasks: BackgroundTasks
):
    """
    Webhook endpoint for incoming WhatsApp messages
    This should be configured in your WhatsApp provider (Twilio, etc.)
    """
    from supabase import create_client
    
    body = await request.json()
    logger.info(f"WhatsApp webhook received: {body}")
    
    # Parse the webhook payload (format depends on provider)
    # This is a generic handler - adjust based on your provider
    
    phone_number = body.get('from') or body.get('From', '').replace('whatsapp:', '').replace('+', '')
    message_text = body.get('body') or body.get('Body', '')
    message_id = body.get('message_id') or body.get('MessageSid')
    
    if not phone_number or not message_text:
        return {"status": "ignored", "reason": "Missing phone or message"}
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    # Check for session code in message
    code_match = re.search(r'\[CODE:(\w+)\]', message_text)
    link_code_match = re.search(r'code[:\s]*(\w{6})', message_text.lower())
    
    session = None
    
    # Try to find existing session by phone
    existing = supabase.table('wa_onboarding_sessions') \
        .select('*, template:template_id(*)') \
        .eq('phone_number', phone_number) \
        .in_('status', ['pending', 'in_progress']) \
        .order('created_at', desc=True) \
        .limit(1) \
        .execute()
    
    if existing.data:
        session = existing.data[0]
    elif code_match or link_code_match:
        # Create new session from link code
        code = code_match.group(1) if code_match else link_code_match.group(1)
        
        link = supabase.table('wa_onboarding_links') \
            .select('*, template:template_id(*)') \
            .eq('link_code', code.lower()) \
            .eq('is_active', True) \
            .single() \
            .execute()
        
        if link.data:
            # Create session
            session_code = generate_session_code()
            new_session = supabase.table('wa_onboarding_sessions').insert({
                'mfd_user_id': link.data['mfd_user_id'],
                'template_id': link.data['template_id'],
                'session_code': session_code,
                'phone_number': phone_number,
                'status': 'in_progress',
                'started_at': datetime.utcnow().isoformat(),
            }).select('*, template:template_id(*)').single().execute()
            
            session = new_session.data
            
            # Update link stats
            supabase.table('wa_onboarding_links').update({
                'total_clicks': link.data['total_clicks'] + 1
            }).eq('id', link.data['id']).execute()
            
            # Send welcome message
            welcome = link.data['template']['welcome_message']
            background_tasks.add_task(
                send_whatsapp_message, phone_number, welcome, session['id']
            )
            
            # Send first question
            questions = link.data['template']['questions']
            if questions:
                first_q = OnboardingQuestion(**questions[0])
                question_msg = format_question_message(first_q, 0, len(questions))
                background_tasks.add_task(
                    send_whatsapp_message, phone_number, question_msg, session['id']
                )
            
            return {"status": "session_created", "session_id": session['id']}
    
    if not session:
        # No active session - send help message
        background_tasks.add_task(
            send_whatsapp_message,
            phone_number,
            "Hi! 👋 It looks like you don't have an active form session. Please use the link provided by your financial advisor to start.",
            None
        )
        return {"status": "no_session"}
    
    # Log incoming message
    supabase.table('wa_message_log').insert({
        'session_id': session['id'],
        'direction': 'inbound',
        'phone_number': phone_number,
        'message_content': message_text,
        'wa_message_id': message_id,
    }).execute()
    
    # Process the response
    template = session['template']
    questions = template['questions']
    current_index = session['current_question_index']
    responses = session.get('responses', {})
    
    if current_index >= len(questions):
        # Already completed
        background_tasks.add_task(
            send_whatsapp_message,
            phone_number,
            "You've already completed this form. Thank you! ✅",
            session['id']
        )
        return {"status": "already_completed"}
    
    # Validate current response
    current_question = OnboardingQuestion(**questions[current_index])
    
    # Handle skip
    if message_text.lower() == 'skip' and not current_question.required:
        responses[current_question.id] = None
    else:
        is_valid, processed_value = validate_response(message_text, current_question)
        
        if not is_valid:
            # Send validation error
            background_tasks.add_task(
                send_whatsapp_message,
                phone_number,
                f"❌ {processed_value}\n\nPlease try again.",
                session['id']
            )
            return {"status": "validation_error"}
        
        responses[current_question.id] = processed_value
        
        # Update respondent name if this is the name field
        if current_question.id == 'name':
            supabase.table('wa_onboarding_sessions').update({
                'respondent_name': processed_value
            }).eq('id', session['id']).execute()
    
    # Move to next question
    next_index = current_index + 1
    
    # Check for conditional questions
    while next_index < len(questions):
        next_q = questions[next_index]
        if 'condition' in next_q and next_q['condition']:
            cond = next_q['condition']
            cond_value = responses.get(cond['field'])
            expected = cond['value']
            
            # Check if condition is met
            if isinstance(expected, list):
                if cond_value not in expected:
                    next_index += 1
                    continue
            elif cond_value != expected:
                next_index += 1
                continue
        break
    
    # Update session
    update_data = {
        'current_question_index': next_index,
        'responses': responses,
        'status': 'in_progress',
    }
    
    if next_index >= len(questions):
        # Form completed
        update_data['status'] = 'completed'
        update_data['completed_at'] = datetime.utcnow().isoformat()
        
        # Send completion message
        background_tasks.add_task(
            send_whatsapp_message,
            phone_number,
            template['completion_message'],
            session['id']
        )
        
        # Update link completion stats
        if 'link_id' in session:
            supabase.table('wa_onboarding_links').update({
                'total_completions': session.get('link', {}).get('total_completions', 0) + 1
            }).eq('id', session['link_id']).execute()
    else:
        # Send next question
        next_question = OnboardingQuestion(**questions[next_index])
        question_msg = format_question_message(next_question, next_index, len(questions))
        background_tasks.add_task(
            send_whatsapp_message,
            phone_number,
            question_msg,
            session['id']
        )
    
    supabase.table('wa_onboarding_sessions').update(update_data).eq('id', session['id']).execute()
    
    return {
        "status": "response_recorded",
        "question_index": current_index,
        "next_index": next_index,
        "completed": next_index >= len(questions)
    }


@router.delete("/sessions/{session_id}")
async def delete_session(
    session_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Delete an onboarding session"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    supabase.table('wa_onboarding_sessions') \
        .delete() \
        .eq('id', session_id) \
        .eq('mfd_user_id', current_user['id']) \
        .execute()
    
    return {"success": True}


@router.delete("/links/{link_id}")
async def delete_link(
    link_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Delete an onboarding link"""
    from supabase import create_client
    
    supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
    
    supabase.table('wa_onboarding_links') \
        .delete() \
        .eq('id', link_id) \
        .eq('mfd_user_id', current_user['id']) \
        .execute()
    
    return {"success": True}











