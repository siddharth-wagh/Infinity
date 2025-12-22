"""
Authentication middleware for Supabase JWT verification
"""

import logging
from typing import Optional, Dict, Any
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import jwt
from jwt import PyJWKClient

from app.core.config import settings

logger = logging.getLogger(__name__)

security = HTTPBearer()


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security)
) -> Dict[str, Any]:
    """
    Verify Supabase JWT token and extract user information
    
    Args:
        credentials: HTTP Bearer token credentials
    
    Returns:
        Dictionary with user information (id, email, mfd_user_id, etc.)
    
    Raises:
        HTTPException: If token is invalid or expired
    """
    token = credentials.credentials
    
    try:
        # Supabase JWT verification
        # In production, verify against Supabase's public key
        # For now, decode without verification (should be replaced with proper verification)
        
        # Decode token (without verification for now - should verify against Supabase public key)
        # TODO: Implement proper Supabase JWT verification using their public key
        decoded_token = jwt.decode(
            token,
            options={"verify_signature": False}  # TODO: Enable signature verification
        )
        
        # Extract user information
        user_id = decoded_token.get('sub') or decoded_token.get('user_id')
        email = decoded_token.get('email')
        mfd_user_id = decoded_token.get('mfd_user_id') or decoded_token.get('assigned_mfd_user_id')
        
        if not user_id:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid token: missing user ID"
            )
        
        return {
            "id": user_id,
            "email": email,
            "mfd_user_id": mfd_user_id,
            "raw_token": decoded_token
        }
        
    except jwt.ExpiredSignatureError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token has expired"
        )
    except jwt.InvalidTokenError as e:
        logger.error(f"Invalid token: {e}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token"
        )
    except Exception as e:
        logger.error(f"Token verification error: {e}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token verification failed"
        )


async def get_optional_user(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(security)
) -> Optional[Dict[str, Any]]:
    """
    Optional authentication - returns None if no token provided
    
    Useful for endpoints that work with or without authentication
    """
    if not credentials:
        return None
    
    try:
        return await get_current_user(credentials)
    except HTTPException:
        return None


async def get_user_from_token(token: str) -> Optional[Dict[str, Any]]:
    """
    Directly extract user from token string (no FastAPI Depends)
    Useful for legacy endpoints where you have the raw token
    
    Args:
        token: JWT token string
    
    Returns:
        Dictionary with user info or None if invalid
    """
    if not token:
        return None
    
    try:
        decoded_token = jwt.decode(
            token,
            options={"verify_signature": False}
        )
        
        user_id = decoded_token.get('sub') or decoded_token.get('user_id')
        email = decoded_token.get('email')
        
        if not user_id:
            return None
        
        return {
            "id": user_id,
            "email": email,
        }
    except Exception as e:
        logger.error(f"Token decode error: {e}")
        return None

