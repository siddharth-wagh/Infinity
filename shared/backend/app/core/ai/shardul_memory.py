"""
Shardul Memory System
Stores and retrieves conversation history and key facts for each MFD
"""

import json
import os
import logging
from datetime import datetime
from typing import Dict, Any, List, Optional
from pathlib import Path

logger = logging.getLogger(__name__)

# Memory file location
MEMORY_DIR = Path(__file__).parent.parent.parent.parent / "data"
MEMORY_FILE = MEMORY_DIR / "shardul_memories.json"


class ShardulMemory:
    """
    Memory system for Shardul AI
    Stores conversation history, key facts, and preferences per MFD
    """
    
    def __init__(self):
        self._ensure_memory_file_exists()
        self._memories: Dict[str, Dict[str, Any]] = self._load_memories()
    
    def _ensure_memory_file_exists(self):
        """Create memory file if it doesn't exist"""
        try:
            MEMORY_DIR.mkdir(parents=True, exist_ok=True)
            if not MEMORY_FILE.exists():
                with open(MEMORY_FILE, 'w', encoding='utf-8') as f:
                    json.dump({}, f, indent=2)
                logger.info(f"Created new memory file at {MEMORY_FILE}")
        except Exception as e:
            logger.error(f"Error creating memory file: {e}")
    
    def _load_memories(self) -> Dict[str, Dict[str, Any]]:
        """Load memories from JSON file"""
        try:
            if MEMORY_FILE.exists():
                with open(MEMORY_FILE, 'r', encoding='utf-8') as f:
                    return json.load(f)
        except Exception as e:
            logger.error(f"Error loading memories: {e}")
        return {}
    
    def _save_memories(self):
        """Save memories to JSON file"""
        try:
            with open(MEMORY_FILE, 'w', encoding='utf-8') as f:
                json.dump(self._memories, f, indent=2, ensure_ascii=False, default=str)
            logger.debug("Memories saved successfully")
        except Exception as e:
            logger.error(f"Error saving memories: {e}")
    
    def get_mfd_memory(self, mfd_user_id: str) -> Dict[str, Any]:
        """Get or create memory for an MFD"""
        if mfd_user_id not in self._memories:
            self._memories[mfd_user_id] = {
                "mfd_id": mfd_user_id,
                "first_interaction": datetime.now().isoformat(),
                "last_interaction": datetime.now().isoformat(),
                "total_conversations": 0,
                "conversation_history": [],  # Last N conversations
                "key_facts": [],  # Important things to remember
                "frequently_asked_clients": [],  # Clients they ask about often
                "preferences": {
                    "language": "en-IN",
                    "response_style": "professional"
                },
                "entities_created": {
                    "tasks": 0,
                    "touchpoints": 0,
                    "ebus": 0,
                    "ncas": 0
                }
            }
            self._save_memories()
        return self._memories[mfd_user_id]
    
    def add_conversation(
        self, 
        mfd_user_id: str, 
        user_message: str, 
        shardul_response: str,
        intent: str = "unknown",
        entities_mentioned: List[str] = None
    ):
        """
        Add a conversation turn to memory
        
        Args:
            mfd_user_id: MFD's user ID
            user_message: What the user said
            shardul_response: Shardul's response
            intent: Detected intent
            entities_mentioned: Clients/entities mentioned
        """
        memory = self.get_mfd_memory(mfd_user_id)
        
        conversation_entry = {
            "timestamp": datetime.now().isoformat(),
            "user": user_message,
            "shardul": shardul_response[:500],  # Truncate long responses
            "intent": intent,
            "entities": entities_mentioned or []
        }
        
        # Keep last 50 conversations
        memory["conversation_history"].append(conversation_entry)
        if len(memory["conversation_history"]) > 50:
            memory["conversation_history"] = memory["conversation_history"][-50:]
        
        # Update stats
        memory["last_interaction"] = datetime.now().isoformat()
        memory["total_conversations"] += 1
        
        # Track frequently asked clients
        if entities_mentioned:
            for entity in entities_mentioned:
                if entity not in memory["frequently_asked_clients"]:
                    memory["frequently_asked_clients"].append(entity)
                # Keep top 20 most recent
                memory["frequently_asked_clients"] = memory["frequently_asked_clients"][-20:]
        
        self._memories[mfd_user_id] = memory
        self._save_memories()
    
    def add_key_fact(self, mfd_user_id: str, fact: str):
        """Add a key fact to remember about this MFD"""
        memory = self.get_mfd_memory(mfd_user_id)
        
        fact_entry = {
            "fact": fact,
            "added": datetime.now().isoformat()
        }
        
        # Avoid duplicates
        existing_facts = [f["fact"] for f in memory["key_facts"]]
        if fact not in existing_facts:
            memory["key_facts"].append(fact_entry)
            # Keep last 20 facts
            if len(memory["key_facts"]) > 20:
                memory["key_facts"] = memory["key_facts"][-20:]
            
            self._memories[mfd_user_id] = memory
            self._save_memories()
    
    def record_entity_created(self, mfd_user_id: str, entity_type: str):
        """Record that an entity was created"""
        memory = self.get_mfd_memory(mfd_user_id)
        
        if entity_type in memory["entities_created"]:
            memory["entities_created"][entity_type] += 1
            self._memories[mfd_user_id] = memory
            self._save_memories()
    
    def update_preference(self, mfd_user_id: str, key: str, value: Any):
        """Update an MFD preference"""
        memory = self.get_mfd_memory(mfd_user_id)
        memory["preferences"][key] = value
        self._memories[mfd_user_id] = memory
        self._save_memories()
    
    def get_context_for_prompt(self, mfd_user_id: str, max_history: int = 5) -> str:
        """
        Get context string to include in Shardul's prompt
        
        Args:
            mfd_user_id: MFD's user ID
            max_history: How many recent conversations to include
        
        Returns:
            Context string for the AI prompt
        """
        memory = self.get_mfd_memory(mfd_user_id)
        
        context_parts = []
        
        # Add key facts
        if memory["key_facts"]:
            facts = [f["fact"] for f in memory["key_facts"][-5:]]
            context_parts.append(f"Key facts about this advisor: {'; '.join(facts)}")
        
        # Add frequently asked clients
        if memory["frequently_asked_clients"]:
            clients = memory["frequently_asked_clients"][-5:]
            context_parts.append(f"Clients they often ask about: {', '.join(clients)}")
        
        # Add recent conversation summary
        recent = memory["conversation_history"][-max_history:]
        if recent:
            history_summary = []
            for conv in recent:
                history_summary.append(f"User: {conv['user'][:100]}")
                history_summary.append(f"Shardul: {conv['shardul'][:100]}")
            context_parts.append(f"Recent conversation:\n" + "\n".join(history_summary))
        
        # Add stats
        stats = memory["entities_created"]
        total_entities = sum(stats.values())
        if total_entities > 0:
            context_parts.append(
                f"You've helped this advisor create {stats['tasks']} tasks, "
                f"{stats['touchpoints']} touchpoints, {stats['ebus']} EBUs, "
                f"{stats['ncas']} NCAs."
            )
        
        return "\n\n".join(context_parts) if context_parts else ""
    
    def get_greeting_context(self, mfd_user_id: str) -> str:
        """Get personalized greeting context"""
        memory = self.get_mfd_memory(mfd_user_id)
        
        total_convos = memory["total_conversations"]
        
        if total_convos == 0:
            return "This is a new user. Give them a warm welcome!"
        elif total_convos < 5:
            return f"You've chatted {total_convos} times before. They're still getting familiar with you."
        elif total_convos < 20:
            return f"A regular user with {total_convos} conversations. They know how you work."
        else:
            return f"A power user! {total_convos} conversations. Be efficient and helpful."
    
    def clear_memory(self, mfd_user_id: str):
        """Clear memory for an MFD (for testing/reset)"""
        if mfd_user_id in self._memories:
            del self._memories[mfd_user_id]
            self._save_memories()
            logger.info(f"Cleared memory for MFD: {mfd_user_id}")


# Singleton instance
_memory_instance: Optional[ShardulMemory] = None


def get_shardul_memory() -> ShardulMemory:
    """Get the singleton memory instance"""
    global _memory_instance
    if _memory_instance is None:
        _memory_instance = ShardulMemory()
    return _memory_instance













