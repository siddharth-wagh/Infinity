"""
Entity Manager for Shardul AI
Handles CREATE, UPDATE, DELETE for Tasks, Touchpoints, EBUs, and NCAs
"""

import logging
import uuid
import re
from typing import Dict, Any, List, Optional, Tuple
from datetime import datetime, timedelta
import pytz

from app.core.supabase_client import SupabaseService, get_supabase

logger = logging.getLogger(__name__)

# ===================== DATABASE SCHEMAS =====================
# These are the ACTUAL columns in each table

TASK_COLUMNS = [
    'id', 'title', 'description', 'due_date', 'status', 'priority',
    'is_carried_forward', 'carried_forward_from_date', 'created_at',
    'updated_at', 'assigned_mfd_user_id', 'is_all_day'
]

TOUCHPOINT_COLUMNS = [
    'id', 'client_id', 'title', 'date', 'type', 'notes', 'status',
    'created_at', 'mfd_id', 'assigned_mfd_user_id', 'updated_at', 'is_all_day'
]

EBU_COLUMNS = [
    'id', 'client_id', 'date', 'amount', 'month', 'process', 'task_medium',
    'task_sub_type', 'task_type', 'task_description', 'remark', 'closing_date',
    'due_date', 'business_opportunity_opened', 'business_opportunity_type',
    'status', 'product', 'notes', 'created_at', 'calculated_priority',
    'priority_reason', 'is_priority', 'mfd_id', 'assigned_mfd_user_id', 'is_all_day'
]

NCA_COLUMNS = [
    'id', 'client_id', 'date', 'amount', 'month', 'process', 'product_type',
    'task_type', 'task_description', 'task_medium', 'remark', 'closing_date',
    'due_date', 'turnaround_time', 'product', 'notes', 'created_at', 'mfd_id',
    'assigned_mfd_user_id', 'is_priority', 'calculated_priority', 'priority_reason',
    'status', 'prospect_name', 'age_group', 'gender', 'marital_status',
    'occupation', 'income_group', 'contact', 'area', 'source', 'source_description',
    'conversion_date', 'tools_used', 'is_all_day', 'dependants', 'sourced_by'
]


class EntityManager:
    """Manages CRUD operations for Tasks, Touchpoints, EBUs, and NCAs"""
    
    def __init__(self, mfd_user_id: str):
        self.mfd_user_id = mfd_user_id
        self.supabase = SupabaseService(use_admin=True) if get_supabase() else None
        self.ist = pytz.timezone("Asia/Kolkata")
    
    # ===================== HELPER METHODS =====================
    
    def _generate_id(self, prefix: str) -> str:
        """Generate unique ID with prefix"""
        return f"{prefix}_{uuid.uuid4().hex[:12]}"
    
    def _now_ist(self) -> str:
        """Get current timestamp in IST"""
        return datetime.now(self.ist).isoformat()
    
    def _parse_date(self, date_str: str) -> str:
        """Parse natural language date to YYYY-MM-DD"""
        if not date_str:
            return datetime.now(self.ist).strftime("%Y-%m-%d")
        
        date_str_lower = date_str.lower().strip()
        today = datetime.now(self.ist)
        
        # Handle relative dates
        if date_str_lower in ['today', 'aaj', 'आज']:
            return today.strftime("%Y-%m-%d")
        elif date_str_lower in ['tomorrow', 'kal', 'कल', 'tmrw', 'tmr']:
            return (today + timedelta(days=1)).strftime("%Y-%m-%d")
        elif date_str_lower in ['day after tomorrow', 'parso', 'परसों']:
            return (today + timedelta(days=2)).strftime("%Y-%m-%d")
        elif 'next week' in date_str_lower:
            return (today + timedelta(days=7)).strftime("%Y-%m-%d")
        elif 'next month' in date_str_lower:
            return (today + timedelta(days=30)).strftime("%Y-%m-%d")
        
        # Try parsing as date
        for fmt in ['%Y-%m-%d', '%d/%m/%Y', '%d-%m-%Y', '%d %B %Y', '%B %d', '%d %b']:
            try:
                parsed = datetime.strptime(date_str, fmt)
                if parsed.year < 2000:
                    parsed = parsed.replace(year=today.year)
                return parsed.strftime("%Y-%m-%d")
            except ValueError:
                continue
        
        # Default to today
        return today.strftime("%Y-%m-%d")
    
    def _clean_client_name(self, name: str) -> str:
        """Clean client name - remove 'the client', 'client', etc."""
        if not name:
            return ""
        
        # Remove common prefixes
        patterns_to_remove = [
            r'^the\s+client\s+',
            r'^client\s+',
            r'^mr\.?\s+',
            r'^mrs\.?\s+',
            r'^ms\.?\s+',
            r'^shri\.?\s+',
            r'^smt\.?\s+',
        ]
        
        cleaned = name.strip()
        for pattern in patterns_to_remove:
            cleaned = re.sub(pattern, '', cleaned, flags=re.IGNORECASE)
        
        return cleaned.strip()
    
    def _find_client_id(self, client_name: str) -> Optional[str]:
        """Find client ID by name (case-insensitive, partial match)"""
        if not client_name or not self.supabase:
            return None
        
        cleaned_name = self._clean_client_name(client_name)
        if not cleaned_name:
            return None
        
        try:
            # Try exact match first
            result = self.supabase.client.table('clients').select('id, name').ilike('name', f'%{cleaned_name}%').eq('assigned_mfd_user_id', self.mfd_user_id).limit(1).execute()
            
            if result.data:
                logger.info(f"Found client: {result.data[0]['name']} for search: {cleaned_name}")
                return result.data[0]['id']
            
            # Try without MFD filter (for shared clients)
            result = self.supabase.client.table('clients').select('id, name').ilike('name', f'%{cleaned_name}%').limit(1).execute()
            
            if result.data:
                logger.info(f"Found shared client: {result.data[0]['name']} for search: {cleaned_name}")
                return result.data[0]['id']
            
            logger.warning(f"No client found for: {cleaned_name}")
            return None
            
        except Exception as e:
            logger.error(f"Error finding client: {e}")
            return None
    
    # ===================== TASK OPERATIONS =====================
    
    async def create_task(self, data: Dict[str, Any]) -> Tuple[bool, str]:
        """
        Create a new task
        
        Required: title
        Optional: description, due_date, priority
        """
        if not self.supabase or not self.mfd_user_id:
            return False, "❌ Not authenticated"
        
        title = data.get('title') or data.get('description', 'Task')
        due_date = self._parse_date(data.get('due_date', data.get('date', 'tomorrow')))
        priority = data.get('priority', 'normal').lower()
        
        task_data = {
            'id': self._generate_id('task'),
            'title': title[:200],  # Truncate if too long
            'description': data.get('description', title),
            'due_date': due_date,
            'status': 'pending',
            'priority': priority if priority in ['normal', 'priority', 'high', 'low'] else 'normal',
            'is_all_day': True,
            'is_carried_forward': False,
            'created_at': self._now_ist(),
            'updated_at': self._now_ist(),
            'assigned_mfd_user_id': self.mfd_user_id,
        }
        
        try:
            logger.info(f"Creating task: {task_data}")
            result = self.supabase.client.table('tasks_new').insert(task_data).execute()
            logger.info(f"Task created: {result.data}")
            
            return True, f"✅ Task created!\n\n📋 **{title}**\n📆 Due: {due_date}\n🔥 Priority: {priority.title()}\n\n*View in Broker Diary → Tasks*"
        except Exception as e:
            logger.error(f"Task creation error: {e}")
            return False, f"❌ Failed to create task: {str(e)}"
    
    async def update_task(self, task_id: str, data: Dict[str, Any]) -> Tuple[bool, str]:
        """Update an existing task"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        update_data = {'updated_at': self._now_ist()}
        
        if 'title' in data:
            update_data['title'] = data['title']
        if 'description' in data:
            update_data['description'] = data['description']
        if 'due_date' in data or 'date' in data:
            update_data['due_date'] = self._parse_date(data.get('due_date', data.get('date')))
        if 'status' in data:
            update_data['status'] = data['status']
        if 'priority' in data:
            update_data['priority'] = data['priority']
        
        try:
            result = self.supabase.client.table('tasks_new').update(update_data).eq('id', task_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Task updated!"
        except Exception as e:
            logger.error(f"Task update error: {e}")
            return False, f"❌ Failed to update task: {str(e)}"
    
    async def delete_task(self, task_id: str) -> Tuple[bool, str]:
        """Delete a task"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        try:
            self.supabase.client.table('tasks_new').delete().eq('id', task_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Task deleted!"
        except Exception as e:
            logger.error(f"Task deletion error: {e}")
            return False, f"❌ Failed to delete task: {str(e)}"
    
    # ===================== TOUCHPOINT OPERATIONS =====================
    
    async def create_touchpoint(self, data: Dict[str, Any]) -> Tuple[bool, str]:
        """
        Create a new touchpoint
        
        Required: client_name OR client_id
        Optional: title, date, type, notes
        """
        if not self.supabase or not self.mfd_user_id:
            return False, "❌ Not authenticated"
        
        # Find client
        client_name = self._clean_client_name(data.get('client_name', ''))
        client_id = data.get('client_id') or self._find_client_id(client_name)
        
        if not client_id:
            return False, f"❌ Couldn't find client '{client_name}'. Please check the name and try again."
        
        title = data.get('title', 'Follow up')
        date_str = self._parse_date(data.get('date', 'tomorrow'))
        tp_type = data.get('type', 'call').lower()
        
        # Map common terms to valid types
        type_mapping = {
            'meeting': 'meeting', 'meet': 'meeting', 'visit': 'meeting',
            'call': 'call', 'phone': 'call', 'ring': 'call',
            'email': 'email', 'mail': 'email',
            'review': 'review', 'portfolio review': 'review',
            'followup': 'follow_up', 'follow up': 'follow_up', 'follow-up': 'follow_up',
        }
        tp_type = type_mapping.get(tp_type, 'call')
        
        touchpoint_data = {
            'id': self._generate_id('tp'),
            'client_id': client_id,
            'title': title,
            'date': f"{date_str}T10:00:00",  # Default 10 AM
            'type': tp_type,
            'notes': data.get('notes', 'Created via Shardul AI'),
            'status': 'scheduled',
            'is_all_day': False,
            'created_at': self._now_ist(),
            'assigned_mfd_user_id': self.mfd_user_id,
        }
        
        try:
            logger.info(f"Creating touchpoint: {touchpoint_data}")
            result = self.supabase.client.table('touchpoints').insert(touchpoint_data).execute()
            logger.info(f"Touchpoint created: {result.data}")
            
            return True, f"✅ Touchpoint created!\n\n📅 **{title}** with **{client_name}**\n📆 Date: {date_str}\n📞 Type: {tp_type}\n\n*View in Client Profile → Touchpoints*"
        except Exception as e:
            logger.error(f"Touchpoint creation error: {e}")
            return False, f"❌ Failed to create touchpoint: {str(e)}"
    
    async def update_touchpoint(self, touchpoint_id: str, data: Dict[str, Any]) -> Tuple[bool, str]:
        """Update an existing touchpoint"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        update_data = {'updated_at': self._now_ist()}
        
        if 'title' in data:
            update_data['title'] = data['title']
        if 'date' in data:
            update_data['date'] = f"{self._parse_date(data['date'])}T10:00:00"
        if 'type' in data:
            update_data['type'] = data['type']
        if 'notes' in data:
            update_data['notes'] = data['notes']
        if 'status' in data:
            update_data['status'] = data['status']
        
        try:
            result = self.supabase.client.table('touchpoints').update(update_data).eq('id', touchpoint_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Touchpoint updated!"
        except Exception as e:
            logger.error(f"Touchpoint update error: {e}")
            return False, f"❌ Failed to update touchpoint: {str(e)}"
    
    async def delete_touchpoint(self, touchpoint_id: str) -> Tuple[bool, str]:
        """Delete a touchpoint"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        try:
            self.supabase.client.table('touchpoints').delete().eq('id', touchpoint_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Touchpoint deleted!"
        except Exception as e:
            logger.error(f"Touchpoint deletion error: {e}")
            return False, f"❌ Failed to delete touchpoint: {str(e)}"
    
    # ===================== EBU OPERATIONS =====================
    
    async def create_ebu(self, data: Dict[str, Any]) -> Tuple[bool, str]:
        """
        Create a new EBU (Existing Business Update / Business Opportunity)
        
        Required: client_name OR client_id
        Optional: product, amount, date, notes
        """
        if not self.supabase or not self.mfd_user_id:
            return False, "❌ Not authenticated"
        
        # Find client
        client_name = self._clean_client_name(data.get('client_name', ''))
        client_id = data.get('client_id') or self._find_client_id(client_name)
        
        if not client_id:
            return False, f"❌ Couldn't find client '{client_name}'. Please check the name and try again."
        
        product = data.get('product', 'SIP')
        amount = data.get('amount', 0)
        date_str = self._parse_date(data.get('date', 'today'))
        
        ebu_data = {
            'id': self._generate_id('ebu'),
            'client_id': client_id,
            'date': date_str,
            'amount': amount if amount else 0,
            'product': product,
            'task_description': data.get('description', f'{product} opportunity'),
            'notes': data.get('notes', 'Created via Shardul AI'),
            'status': 'open',
            'business_opportunity_opened': True,
            'is_all_day': True,
            'created_at': self._now_ist(),
            'assigned_mfd_user_id': self.mfd_user_id,
        }
        
        try:
            logger.info(f"Creating EBU: {ebu_data}")
            result = self.supabase.client.table('ebu').insert(ebu_data).execute()
            logger.info(f"EBU created: {result.data}")
            
            amount_str = f"₹{amount:,.0f}" if amount else "TBD"
            return True, f"✅ Business Opportunity created!\n\n💼 **{product}** for **{client_name}**\n💰 Amount: {amount_str}\n📆 Date: {date_str}\n\n*View in Broker Diary → Business Opportunities*"
        except Exception as e:
            logger.error(f"EBU creation error: {e}")
            return False, f"❌ Failed to create EBU: {str(e)}"
    
    async def update_ebu(self, ebu_id: str, data: Dict[str, Any]) -> Tuple[bool, str]:
        """Update an existing EBU"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        update_data = {}
        
        if 'product' in data:
            update_data['product'] = data['product']
        if 'amount' in data:
            update_data['amount'] = data['amount']
        if 'date' in data:
            update_data['date'] = self._parse_date(data['date'])
        if 'notes' in data:
            update_data['notes'] = data['notes']
        if 'status' in data:
            update_data['status'] = data['status']
        
        try:
            result = self.supabase.client.table('ebu').update(update_data).eq('id', ebu_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Business Opportunity updated!"
        except Exception as e:
            logger.error(f"EBU update error: {e}")
            return False, f"❌ Failed to update EBU: {str(e)}"
    
    async def delete_ebu(self, ebu_id: str) -> Tuple[bool, str]:
        """Delete an EBU"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        try:
            self.supabase.client.table('ebu').delete().eq('id', ebu_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Business Opportunity deleted!"
        except Exception as e:
            logger.error(f"EBU deletion error: {e}")
            return False, f"❌ Failed to delete EBU: {str(e)}"
    
    # ===================== NCA OPERATIONS =====================
    
    async def create_nca(self, data: Dict[str, Any]) -> Tuple[bool, str]:
        """
        Create a new NCA (New Client Acquisition / Prospect)
        
        Required: prospect_name
        Optional: source, contact, area, date, notes
        """
        if not self.supabase or not self.mfd_user_id:
            return False, "❌ Not authenticated"
        
        prospect_name = data.get('prospect_name', data.get('name', ''))
        if not prospect_name:
            return False, "❌ Please provide the prospect's name."
        
        date_str = self._parse_date(data.get('date', 'today'))
        nca_id = self._generate_id('nca')
        
        nca_data = {
            'id': nca_id,
            'client_id': nca_id,  # Use same ID for client_id (prospect)
            'prospect_name': prospect_name,
            'date': date_str,
            'amount': data.get('amount', 0),
            'source': data.get('source', ''),
            'contact': data.get('contact', data.get('phone', '')),
            'area': data.get('area', ''),
            'notes': data.get('notes', 'Created via Shardul AI'),
            'status': 'open',
            'is_all_day': True,
            'created_at': self._now_ist(),
            'assigned_mfd_user_id': self.mfd_user_id,
        }
        
        # Add optional demographic data
        if 'age_group' in data:
            nca_data['age_group'] = data['age_group']
        if 'gender' in data:
            nca_data['gender'] = data['gender']
        if 'occupation' in data:
            nca_data['occupation'] = data['occupation']
        if 'income_group' in data:
            nca_data['income_group'] = data['income_group']
        
        try:
            logger.info(f"Creating NCA: {nca_data}")
            result = self.supabase.client.table('nca').insert(nca_data).execute()
            logger.info(f"NCA created: {result.data}")
            
            return True, f"✅ Prospect/NCA created!\n\n👤 **{prospect_name}**\n📆 Date: {date_str}\n📍 Source: {data.get('source', 'Not specified')}\n\n*View in Broker Diary → Prospects/Leads*"
        except Exception as e:
            logger.error(f"NCA creation error: {e}")
            return False, f"❌ Failed to create NCA: {str(e)}"
    
    async def update_nca(self, nca_id: str, data: Dict[str, Any]) -> Tuple[bool, str]:
        """Update an existing NCA"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        update_data = {}
        
        if 'prospect_name' in data:
            update_data['prospect_name'] = data['prospect_name']
        if 'date' in data:
            update_data['date'] = self._parse_date(data['date'])
        if 'source' in data:
            update_data['source'] = data['source']
        if 'contact' in data:
            update_data['contact'] = data['contact']
        if 'area' in data:
            update_data['area'] = data['area']
        if 'notes' in data:
            update_data['notes'] = data['notes']
        if 'status' in data:
            update_data['status'] = data['status']
        
        try:
            result = self.supabase.client.table('nca').update(update_data).eq('id', nca_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Prospect/NCA updated!"
        except Exception as e:
            logger.error(f"NCA update error: {e}")
            return False, f"❌ Failed to update NCA: {str(e)}"
    
    async def delete_nca(self, nca_id: str) -> Tuple[bool, str]:
        """Delete an NCA"""
        if not self.supabase:
            return False, "❌ Not authenticated"
        
        try:
            self.supabase.client.table('nca').delete().eq('id', nca_id).eq('assigned_mfd_user_id', self.mfd_user_id).execute()
            return True, f"✅ Prospect/NCA deleted!"
        except Exception as e:
            logger.error(f"NCA deletion error: {e}")
            return False, f"❌ Failed to delete NCA: {str(e)}"


# ===================== INTENT DETECTION =====================

# Keywords for detecting entity types and actions
ENTITY_KEYWORDS = {
    'task': [
        'task', 'todo', 'to-do', 'to do', 'reminder', 'remind', 'याद दिलाओ',
        'कार्य', 'काम', 'work item', 'action item'
    ],
    'touchpoint': [
        'touchpoint', 'touch point', 'संपर्क', 'भेट', 'follow up', 'followup',
        'follow-up', 'check in', 'meeting', 'meet', 'call', 'phone',
        'schedule', 'appointment', 'visit', 'मीटिंग', 'मुलाकात', 'फोन करो',
        'portfolio review', 'review meeting'
    ],
    'ebu': [
        'ebu', 'business opportunity', 'biz opp', 'opportunity', 'investment',
        'sip', 'lumpsum', 'lump sum', 'mutual fund', 'insurance', 'policy',
        'premium', 'renewal', 'cross sell', 'upsell', 'निवेश', 'व्यापार',
        'existing business', 'business update'
    ],
    'nca': [
        'nca', 'prospect', 'lead', 'new client', 'potential client',
        'referral', 'new business', 'acquisition', 'नया ग्राहक', 'संभावित ग्राहक',
        'new lead', 'fresh lead'
    ]
}

ACTION_KEYWORDS = {
    'create': [
        'create', 'add', 'make', 'schedule', 'set', 'book', 'new',
        'बनाओ', 'जोड़ो', 'करो', 'log', 'record', 'enter', 'put'
    ],
    'update': [
        'update', 'change', 'modify', 'edit', 'reschedule', 'move',
        'बदलो', 'अपडेट करो', 'shift', 'postpone', 'prepone'
    ],
    'delete': [
        'delete', 'remove', 'cancel', 'drop', 'हटाओ', 'रद्द करो',
        'clear', 'get rid of'
    ]
}


def detect_entity_intent(query: str) -> Tuple[Optional[str], Optional[str]]:
    """
    Detect entity type and action from query
    
    Returns: (entity_type, action) or (None, None)
    """
    query_lower = query.lower()
    
    # Detect entity type
    entity_type = None
    for etype, keywords in ENTITY_KEYWORDS.items():
        if any(kw in query_lower for kw in keywords):
            entity_type = etype
            break
    
    # Detect action
    action = None
    for act, keywords in ACTION_KEYWORDS.items():
        if any(kw in query_lower for kw in keywords):
            action = act
            break
    
    # Default action is create if entity detected but no action
    if entity_type and not action:
        action = 'create'
    
    return entity_type, action













