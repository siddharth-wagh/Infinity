"""
Database operations for meetings
"""

import logging
from typing import List, Dict, Any, Optional

from app.core.supabase_client import get_supabase, SupabaseService

logger = logging.getLogger(__name__)


async def get_user_meetings(user_id: str, limit: int = 10) -> List[Dict[str, Any]]:
    """
    Get recent meeting summaries for a user
    
    Args:
        user_id: User/MFD ID
        limit: Maximum number of meetings to return
    
    Returns:
        List of meeting dictionaries
    """
    try:
        supabase_service = SupabaseService(use_admin=True)
        
        # Query meetings table (adjust table name based on your schema)
        # This is a placeholder - adjust based on your actual schema
        meetings = supabase_service.client.from_('meetings').select('*').eq(
            'assigned_mfd_user_id', user_id
        ).order('created_at', desc=True).limit(limit).execute()
        
        return meetings.data if meetings.data else []
        
    except Exception as e:
        logger.error(f"Error fetching user meetings: {e}")
        # Return empty list on error
        return []













