"""
Minutes of Meeting (MoM) extraction - extracts Touchpoints and EBUs from meeting text
"""

import logging
import json
from typing import Dict, Any, List
from datetime import datetime
import pytz

from app.core.config import settings
from app.core.ai.openai_client import OpenAIService
from app.core.supabase_client import get_supabase, SupabaseService

logger = logging.getLogger(__name__)


class MoMExtractor:
    """Extracts Touchpoints and EBUs from Minutes of Meeting text"""
    
    def __init__(self, mfd_user_id: str = None):
        self.openai_service = OpenAIService() if settings.OPENAI_API_KEY else None
        self.supabase_service = SupabaseService(use_admin=True) if get_supabase() else None
        self.mfd_user_id = mfd_user_id  # Required for RLS to work
    
    def _validate_date(self, date_str: str, fallback: str) -> str:
        """
        Validate and sanitize a date string
        Returns fallback if date is invalid
        """
        if not date_str:
            return fallback
        
        try:
            # Try to parse the date
            parsed = datetime.strptime(date_str, "%Y-%m-%d")
            
            # Sanity check: day must be 1-31, month 1-12
            if parsed.day > 31 or parsed.month > 12:
                logger.warning(f"Invalid date components: {date_str}, using fallback: {fallback}")
                return fallback
            
            return date_str
        except ValueError:
            # Try other formats
            for fmt in ["%d/%m/%Y", "%m/%d/%Y", "%Y/%m/%d"]:
                try:
                    parsed = datetime.strptime(date_str, fmt)
                    return parsed.strftime("%Y-%m-%d")
                except ValueError:
                    continue
            
            logger.warning(f"Could not parse date: {date_str}, using fallback: {fallback}")
            return fallback
    
    def _validate_time(self, time_str: str) -> bool:
        """Check if time string is valid HH:MM format"""
        if not time_str:
            return False
        try:
            parts = time_str.split(":")
            if len(parts) >= 2:
                hour = int(parts[0])
                minute = int(parts[1])
                return 0 <= hour <= 23 and 0 <= minute <= 59
        except:
            pass
        return False
    
    async def extract(
        self,
        client_id: str,
        minutes_of_meeting_text: str,
        today_date: str
    ) -> Dict[str, Any]:
        """
        Extract Touchpoints and EBUs from MoM text
        
        Args:
            client_id: Client ID
            minutes_of_meeting_text: The MoM text to analyze
            today_date: Today's date in ISO format (YYYY-MM-DD)
        
        Returns:
            Dictionary with touchpoints_to_create and ebus_to_create
        """
        if not self.openai_service:
            raise ValueError("OpenAI API key not configured")
        
        if not self.supabase_service:
            raise ValueError("Database not configured")
        
        # System prompt for extraction
        system_prompt = """You are a deterministic, compliance-focused extraction engine for an MFD CRM.
You DO NOT chat. You DO NOT explain. You ONLY read the Minutes of Meeting text
and output structured JSON strictly following the schema and rules below.

RULES:
1) Read the entire minutes_of_meeting_text.
2) Identify ALL segments related to:
   a) Meetings / calls / reviews (Touchpoints).
   b) Investments or insurance amounts / commitments (Business Opportunities).
3) For every distinct meeting/call/review, create ONE Touchpoint object.
4) For every distinct investment/insurance amount discussion, create ONE Business Opportunity object.

TOUCHPOINT DETECTION:
- Any time the text clearly indicates a meeting, call, review, or discussion that is scheduled/proposed/requested/agreed.
- Trigger phrases: "schedule a meet", "meeting scheduled", "willing to meet", "let's meet", "meet on", "portfolio review", etc.
- meeting_title should be concise: "Retirement Planning Meeting", "Child Education Discussion", etc.

BUSINESS OPPORTUNITY DETECTION:
- Any time the text discusses a specific SIP, lump sum, health insurance, life insurance, or investment amount.
- Trigger phrases: "start a SIP of X", "lump sum of X", "insurance premium of X", "invest X", etc.
- Convert amounts: "1 lakh" = 100000, "2.5 lakhs" = 250000, "1 cr" = 10000000, "10k" = 10000

DATE/TIME HANDLING:
- Explicit dates: "25/12/2025", "Dec 25", etc. → Convert to ISO YYYY-MM-DD
- Relative dates: "next week" = +7 days, "next month" = same day next month, "after 3 months" = +3 months
- Times: "3 pm" → "15:00", "3:30 pm" → "15:30" (24-hour format)

OUTPUT SCHEMA:
{
  "client_id": "<string>",
  "touchpoints_to_create": [
    {
      "title": "<string>",
      "date": "YYYY-MM-DD",
      "time": "HH:MM or null",
      "notes": "<string or null>",
      "source": "MOMENTS_OF_MEETING_AUTO"
    }
  ],
  "ebus_to_create": [
    {
      "ebu_type": "SIP" | "LUMPSUM" | "HEALTH_INSURANCE" | "LIFE_INSURANCE" | "OTHER",
      "product_label": "<short description>",
      "amount": <number or null>,
      "amount_original_text": "<string or null>",
      "currency": "INR",
      "frequency": "MONTHLY" | "ONE_TIME" | "YEARLY" | "UNKNOWN",
      "scheduled_date": "YYYY-MM-DD or null (use null if no specific date mentioned, defaults to today)",
      "notes": "<string or null>",
      "source": "MOMENTS_OF_MEETING_AUTO"
    }
  ]
}

STRICT RULES:
- Do NOT change the schema
- Do NOT add extra keys
- Do NOT write explanations
- Do NOT chat or apologise
- Only output the JSON object
- If nothing found, return empty arrays: {"client_id": "<id>", "touchpoints_to_create": [], "ebus_to_create": []}
"""
        
        user_prompt = f"""Extract Touchpoints and EBUs from this Minutes of Meeting:

client_id = "{client_id}"
today_date = "{today_date}"
minutes_of_meeting_text = "{minutes_of_meeting_text}"

Output ONLY the JSON object."""
        
        # Call OpenAI to extract
        logger.info("Calling OpenAI to extract Touchpoints and EBUs...")
        response = await self.openai_service.chat_completion(
            messages=[{"role": "user", "content": user_prompt}],
            system_prompt=system_prompt,
            temperature=0.1,
            max_tokens=1500,
            response_format={"type": "json_object"}
        )
        
        # Parse JSON response
        try:
            result_json = json.loads(response)
        except json.JSONDecodeError as e:
            logger.error(f"Failed to parse OpenAI JSON response: {e}")
            raise ValueError("Failed to parse extraction results")
        
        touchpoints = result_json.get('touchpoints_to_create', [])
        ebus = result_json.get('ebus_to_create', [])
        
        # Fix None values before validation
        for ebu_item in ebus:
            if ebu_item.get('scheduled_date') is None:
                ebu_item['scheduled_date'] = today_date
        
        logger.info(f"Extracted {len(touchpoints)} touchpoints and {len(ebus)} Business Opportunities")
        
        # Create Touchpoints in database
        created_touchpoints = []
        for tp in touchpoints:
            try:
                import uuid
                
                # Validate and parse date
                date_str = self._validate_date(tp.get('date'), today_date)
                time_str = tp.get('time')
                
                # Combine date and time into a timestamptz
                if time_str and self._validate_time(time_str):
                    date_time_str = f"{date_str}T{time_str}:00"
                else:
                    date_time_str = f"{date_str}T00:00:00"
                
                touchpoint_data = {
                    'id': f"tp_{uuid.uuid4().hex[:12]}",  # Generate unique ID
                    'client_id': client_id,
                    'title': tp['title'],
                    'date': date_time_str,
                    'type': 'meeting',
                    'notes': tp.get('notes'),
                    'status': 'scheduled',
                    'created_at': datetime.now(pytz.UTC).isoformat(),
                }
                
                # CRITICAL: Set assigned_mfd_user_id for RLS to work
                if self.mfd_user_id:
                    touchpoint_data['assigned_mfd_user_id'] = self.mfd_user_id
                
                result = self.supabase_service.client.table('touchpoints').insert(touchpoint_data).execute()
                created_touchpoints.append(result.data[0] if result.data else touchpoint_data)
                logger.info(f"Created Touchpoint: {tp['title']} on {date_str}")
            except Exception as e:
                logger.error(f"Failed to create touchpoint: {e}")
        
        # Create EBUs in database
        created_ebus = []
        for ebu_item in ebus:
            try:
                import uuid
                
                # Validate date
                ebu_date = self._validate_date(ebu_item.get('scheduled_date'), today_date)
                
                ebu_data = {
                    'id': f"ebu_{uuid.uuid4().hex[:12]}",  # Generate unique ID
                    'client_id': client_id,
                    'date': ebu_date,
                    'amount': ebu_item.get('amount') or 0,
                    'product': ebu_item['product_label'],
                    'notes': ebu_item.get('notes'),
                    'status': 'followup',
                    'business_opportunity_opened': True,
                    'created_at': datetime.now(pytz.UTC).isoformat(),
                }
                
                # CRITICAL: Set assigned_mfd_user_id for RLS to work
                if self.mfd_user_id:
                    ebu_data['assigned_mfd_user_id'] = self.mfd_user_id
                
                result = self.supabase_service.client.table('ebu').insert(ebu_data).execute()
                created_ebus.append(result.data[0] if result.data else ebu_data)
                logger.info(f"Created Business Opportunity: {ebu_item['product_label']} - {ebu_item.get('amount')}")
            except Exception as e:
                logger.error(f"Failed to create Business Opportunity: {e}")
        
        logger.info(f"Successfully created {len(created_touchpoints)} touchpoints and {len(created_ebus)} Business Opportunities")
        
        # Return the extraction results
        return result_json

