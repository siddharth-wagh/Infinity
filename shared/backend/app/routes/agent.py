"""
Agent API routes for Shardul AI
"""

import logging
from typing import List, Optional, Dict, Any

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel

from app.core.ai.shardul_agent import ShardulAgent

logger = logging.getLogger(__name__)

router = APIRouter()


class ShardulMessage(BaseModel):
    """Message in conversation history"""
    role: str
    content: str


class AgentRequest(BaseModel):
    """Request model for Shardul agent"""
    query: str
    intent: Optional[str] = None
    state: Optional[str] = 'idle'
    current_form_data: Optional[Dict[str, Any]] = None
    conversation_history: List[ShardulMessage] = []
    language: str = 'en-IN'
    assigned_mfd_user_id: Optional[str] = None


class AgentResponse(BaseModel):
    """Response model for Shardul agent"""
    response: str
    intent: str
    state: str = 'idle'
    extracted_data: Dict[str, Any] = {}
    suggest_campaign: bool = False
    campaign_data: Optional[Dict[str, Any]] = None
    debug: Optional[str] = None


@router.post("", response_model=AgentResponse)
async def shardul_agent_endpoint(request: AgentRequest):
    """
    Shardul AI agent endpoint
    Processes natural language queries and returns intelligent responses
    """
    try:
        # Initialize agent with MFD user ID for data filtering
        agent = ShardulAgent(mfd_user_id=request.assigned_mfd_user_id)
        
        # Convert conversation history to dict format
        history = [
            {"role": msg.role, "content": msg.content}
            for msg in request.conversation_history
        ]
        
        # Process query
        result = await agent.process_query(
            query=request.query,
            language=request.language,
            conversation_history=history
        )
        
        # Build response
        return AgentResponse(
            response=result.get('text', result.get('response', '')),
            intent=result.get('intent', 'general_conversation'),
            state=request.state,
            extracted_data=result.get('extracted_data', {}),
            suggest_campaign=result.get('suggest_campaign', False),
            campaign_data=result.get('campaign_data')
        )
        
    except Exception as e:
        logger.error(f"Shardul agent error: {e}")
        import traceback
        logger.error(traceback.format_exc())
        error_messages = {
            'en-IN': f"I apologize, but I encountered an error: {str(e)}",
            'hi-IN': f"क्षमा करें, एक error आया है: {str(e)}",
            'mr-IN': f"माफ करा, एक error आला आहे: {str(e)}",
            'gu-IN': f"માફ કરશો, એક error આવ્યો છે: {str(e)}"
        }
        
        return AgentResponse(
            response=error_messages.get(request.language, error_messages['en-IN']),
            intent='error',
            state='error',
            debug=str(e)
        )


@router.post("/detect-intent")
async def detect_intent(query: str):
    """
    Detect intent from a query
    Useful for debugging and testing
    """
    try:
        agent = ShardulAgent()
        intent = agent.detect_intent(query)
        return {"query": query, "intent": intent}
    except Exception as e:
        logger.error(f"Intent detection error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/parse-filters")
async def parse_filters(query: str):
    """
    Parse filters from a natural language query
    Useful for debugging and testing
    """
    try:
        agent = ShardulAgent()
        filters = agent.parse_query_filters(query)
        return {"query": query, "filters": filters}
    except Exception as e:
        logger.error(f"Filter parsing error: {e}")
        raise HTTPException(status_code=500, detail=str(e))
