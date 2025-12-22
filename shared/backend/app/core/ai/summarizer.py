"""
Meeting summarization using OpenAI GPT-4o-mini
"""

import logging
from typing import Dict, Any, List, Optional
from datetime import datetime

from app.core.config import settings
from app.core.ai.openai_client import OpenAIService

logger = logging.getLogger(__name__)


class MeetingSummarizer:
    """Handles meeting transcript summarization"""
    
    def __init__(self):
        self.openai_service = OpenAIService() if settings.OPENAI_API_KEY else None
    
    async def summarize(
        self,
        meeting_text: str,
        client_name: Optional[str] = None,
        meeting_date: Optional[datetime] = None,
        attendees: Optional[List[str]] = None,
        meeting_type: Optional[str] = "general"
    ) -> Dict[str, Any]:
        """
        Summarize a meeting transcript
        
        Args:
            meeting_text: The meeting transcript text
            client_name: Optional client name
            meeting_date: Optional meeting date
            attendees: Optional list of attendees
            meeting_type: Type of meeting (general, review, planning, etc.)
        
        Returns:
            Dictionary with summary, key_points, action_items, next_steps, sentiment
        """
        if not self.openai_service:
            logger.warning("OpenAI not configured, using fallback summary")
            return self._fallback_summary(meeting_text)
        
        try:
            system_prompt = """You are a meeting summarization assistant. Create a well-structured summary of the meeting transcript.

Format the summary as follows:

**Key Discussion Points:**
- [Main points discussed]

**Action Items:**
- [Tasks or actions to be taken]

**Next Steps:**
- [Follow-up actions or decisions]

Keep the summary concise but comprehensive. Extract only the most important information."""
            
            user_prompt = f"Summarize this meeting transcript:\n\n{meeting_text}"
            
            if client_name:
                user_prompt = f"Meeting with {client_name}:\n\n{user_prompt}"
            
            if attendees:
                user_prompt = f"Attendees: {', '.join(attendees)}\n\n{user_prompt}"
            
            response = await self.openai_service.chat_completion(
                messages=[{"role": "user", "content": user_prompt}],
                system_prompt=system_prompt,
                temperature=0.3,
                max_tokens=500
            )
            
            summary_text = response or self._fallback_summary(meeting_text)["summary"]
            
            # Extract structured data
            return {
                "summary": summary_text,
                "key_points": self._extract_key_points(summary_text),
                "action_items": self._extract_action_items(summary_text),
                "next_steps": self._extract_next_steps(summary_text),
                "sentiment": self._analyze_sentiment(summary_text)
            }
            
        except Exception as e:
            logger.error(f"Error summarizing meeting: {e}")
            return self._fallback_summary(meeting_text)
    
    def _fallback_summary(self, transcript: str) -> Dict[str, Any]:
        """Simple fallback summary without AI"""
        import re
        sentences = re.split(r'[.!?]\s+', transcript)
        important_sentences = [s.strip() for s in sentences if len(s.strip()) > 15][:5]
        
        if not important_sentences:
            summary = transcript[:200] + "..." if len(transcript) > 200 else transcript
        else:
            summary = "**Key Discussion Points:**\n" + "\n".join(f"- {s}" for s in important_sentences)
        
        return {
            "summary": summary,
            "key_points": important_sentences[:3],
            "action_items": [],
            "next_steps": [],
            "sentiment": "neutral"
        }
    
    def _extract_key_points(self, summary: str) -> List[str]:
        """Extract key points from summary"""
        import re
        # Look for bullet points or numbered lists
        points = re.findall(r'[-•]\s*(.+?)(?=\n|$)', summary)
        if not points:
            # Try numbered lists
            points = re.findall(r'\d+[.)]\s*(.+?)(?=\n|$)', summary)
        return points[:5] if points else []
    
    def _extract_action_items(self, summary: str) -> List[Dict[str, Any]]:
        """Extract action items from summary"""
        import re
        action_section = re.search(r'Action Items?:(.*?)(?=Next Steps|$)', summary, re.DOTALL | re.IGNORECASE)
        if action_section:
            items = re.findall(r'[-•]\s*(.+?)(?=\n|$)', action_section.group(1))
            return [{"task": item.strip(), "status": "pending"} for item in items[:5]]
        return []
    
    def _extract_next_steps(self, summary: str) -> List[str]:
        """Extract next steps from summary"""
        import re
        next_steps_section = re.search(r'Next Steps?:(.*?)$', summary, re.DOTALL | re.IGNORECASE)
        if next_steps_section:
            steps = re.findall(r'[-•]\s*(.+?)(?=\n|$)', next_steps_section.group(1))
            return [step.strip() for step in steps[:5]]
        return []
    
    def _analyze_sentiment(self, summary: str) -> str:
        """Simple sentiment analysis"""
        summary_lower = summary.lower()
        positive_words = ['good', 'great', 'excellent', 'positive', 'success', 'happy', 'satisfied']
        negative_words = ['bad', 'poor', 'concern', 'issue', 'problem', 'unhappy', 'disappointed']
        
        positive_count = sum(1 for word in positive_words if word in summary_lower)
        negative_count = sum(1 for word in negative_words if word in summary_lower)
        
        if positive_count > negative_count:
            return "positive"
        elif negative_count > positive_count:
            return "negative"
        else:
            return "neutral"













