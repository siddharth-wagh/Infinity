"""
Supabase client wrapper for Advisor 360
Manages connection and provides easy access to Supabase functionality
"""

import logging
from typing import Optional
from supabase import create_client, Client

from app.core.config import settings

logger = logging.getLogger(__name__)

# Global Supabase client instance
_supabase_client: Optional[Client] = None


def init_supabase() -> Optional[Client]:
    """Initialize Supabase client"""
    global _supabase_client
    
    if not settings.SUPABASE_URL:
        logger.warning("⚠️ Supabase URL not configured")
        return None
    
    supabase_key = settings.get_supabase_key()
    if not supabase_key:
        logger.error("❌ No Supabase key configured (neither service role nor anon key)")
        return None
    
    try:
        _supabase_client = create_client(settings.SUPABASE_URL, supabase_key)
        key_type = "service_role" if settings.SUPABASE_SERVICE_ROLE_KEY else "anon"
        logger.info(f"✅ Supabase client initialized with {key_type} key")
        logger.info(f"   URL: {settings.SUPABASE_URL}")
        logger.info(f"   RLS bypassed: {bool(settings.SUPABASE_SERVICE_ROLE_KEY)}")
        return _supabase_client
    except Exception as e:
        logger.error(f"❌ Failed to initialize Supabase client: {e}")
        return None


def get_supabase() -> Optional[Client]:
    """Get Supabase client instance"""
    global _supabase_client
    
    if _supabase_client is None:
        _supabase_client = init_supabase()
    
    return _supabase_client


def get_supabase_admin() -> Optional[Client]:
    """
    Get Supabase client with service role key for admin operations
    This bypasses RLS and should be used carefully
    """
    if not settings.SUPABASE_URL or not settings.SUPABASE_SERVICE_ROLE_KEY:
        logger.error("Service role key not configured for admin operations")
        return None
    
    try:
        admin_client = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_ROLE_KEY)
        return admin_client
    except Exception as e:
        logger.error(f"Failed to create admin Supabase client: {e}")
        return None


class SupabaseService:
    """Base service class for Supabase operations"""
    
    def __init__(self, use_admin: bool = False):
        """
        Initialize service with Supabase client
        
        Args:
            use_admin: If True, use service role key to bypass RLS
        """
        self.client = get_supabase_admin() if use_admin else get_supabase()
        if not self.client:
            raise ValueError("Supabase client not initialized")
    
    def execute_query(self, query):
        """
        Execute a query and handle common errors
        
        Args:
            query: Supabase query object
        
        Returns:
            Query response data or empty list/dict on error
        """
        try:
            response = query.execute()
            return response.data if response.data else []
        except Exception as e:
            logger.error(f"Supabase query error: {e}")
            return []
    
    def handle_error(self, operation: str, error: Exception):
        """Log errors consistently"""
        logger.error(f"Supabase {operation} error: {error}")
        logger.error(f"Error type: {type(error).__name__}")













