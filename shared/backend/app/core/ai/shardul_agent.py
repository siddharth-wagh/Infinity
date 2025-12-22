"""
Shardul AI Agent - Natural language processing for Advisor 360
Handles client queries, task creation, and conversational interactions
Enhanced with:
- Full entity CRUD (Tasks, EBUs, NCAs, Touchpoints)
- Financial advisor knowledge
- Smart client insights and analysis
- Actionable recommendations
- Persistent memory per MFD (remembers conversations)
"""

import logging
import re
import json
from typing import Dict, Any, List, Optional
from datetime import datetime, date, timedelta
import pytz

from app.core.config import settings
from app.core.supabase_client import get_supabase, SupabaseService
from app.core.ai.openai_client import OpenAIService
from app.core.ai.shardul_memory import get_shardul_memory, ShardulMemory
from app.core.ai.entity_manager import EntityManager, detect_entity_intent

logger = logging.getLogger(__name__)

# ======================== FINANCIAL KNOWLEDGE BASE ========================
FINANCE_KNOWLEDGE = """
You are Shardul AI, an expert financial advisor assistant with deep knowledge in:

## MUTUAL FUNDS
- Types: Equity (Large/Mid/Small Cap, Sectoral, Thematic), Debt (Liquid, Short/Medium/Long Duration, Credit Risk), Hybrid (Balanced, Aggressive, Conservative), Index Funds, ETFs
- SIP Benefits: Rupee cost averaging, power of compounding, disciplined investing
- Key Metrics: NAV, AUM, Expense Ratio, Exit Load, CAGR, Alpha, Beta, Sharpe Ratio, Standard Deviation
- Taxation: LTCG (>1L = 10%), STCG (15% for equity, as per slab for debt)

## INSURANCE
- Term Insurance: Pure protection, high cover at low cost, ideal 10-15x annual income
- Health Insurance: Family floater vs individual, critical illness riders, super top-up
- ULIP: Insurance + investment combo, 5-year lock-in
- Endowment/Whole Life: Savings + insurance, lower returns

## INVESTMENT PRODUCTS
- PMS: Min ₹50L, discretionary/non-discretionary, for HNIs
- AIF: Cat I (venture, social), Cat II (PE, debt), Cat III (hedge funds)
- Bonds: Government, Corporate, Tax-free, SGBs
- Fixed Deposits: DICGC ₹5L insurance, senior citizen rates

## FINANCIAL PLANNING
- Emergency Fund: 6-12 months expenses in liquid funds
- Retirement: 15-20x annual expenses at retirement
- Children Education: Start early, equity for long term
- Goal-Based Investing: Match time horizon with product

## MARKET INSIGHTS
- Market Cap: Large (top 100), Mid (101-250), Small (251+)
- P/E Ratio: Price to Earnings, valuation metric
- Dividend Yield: Annual dividend / stock price
- Market Cycles: Bull, Bear, Consolidation phases

## COMPLIANCE
- KYC: Mandatory for all investments
- FATCA/CRS: For foreign tax compliance
- Nomination: Always add nominee
- E-Sign: Aadhaar-based digital signing
"""

# ======================== CLIENT ANALYSIS PROMPTS ========================
CLIENT_INSIGHT_PROMPT = """
Analyze this client portfolio and provide:
1. **Risk Assessment**: Is their current allocation suitable for their risk profile?
2. **Gap Analysis**: What products/coverage are they missing?
3. **Actionable Recommendations**: Specific steps you'd advise
4. **Upsell Opportunities**: Products that could benefit them
5. **Priority Action**: The ONE thing to do next

Client Data:
{client_data}

Provide specific, actionable insights. Be direct and helpful.
"""


class ShardulAgent:
    """
    Shardul AI Agent for natural language understanding and task automation
    Now with persistent memory - remembers conversations per MFD!
    """
    
    def __init__(self, mfd_user_id: Optional[str] = None):
        """
        Initialize Shardul Agent
        
        Args:
            mfd_user_id: MFD user ID for filtering data
        """
        self.mfd_user_id = mfd_user_id
        self.supabase_service = SupabaseService(use_admin=True) if get_supabase() else None
        self.openai_service = OpenAIService() if settings.OPENAI_API_KEY else None
        self.memory = get_shardul_memory()  # Persistent memory system
        self.entity_manager = EntityManager(mfd_user_id) if mfd_user_id else None  # Entity CRUD handler
    
    def detect_intent(self, query: str) -> str:
        """
        Detect user intent from query - Enhanced with smart keyword detection
        
        Args:
            query: User's natural language query
        
        Returns:
            Detected intent string
        """
        query_lower = query.lower()
        
        # First, use EntityManager's smart detection
        entity_type, action = detect_entity_intent(query)
        if entity_type and action:
            logger.info(f"Detected entity intent: {action}_{entity_type}")
            return f"{action}_{entity_type}"
        
        # Additional keyword-based detection for edge cases
        # Task keywords (explicit)
        if any(word in query_lower for word in ['task', 'कार्य', 'काम', 'remind', 'reminder']):
            if any(word in query_lower for word in ['delete', 'remove', 'cancel']):
                return 'delete_task'
            elif any(word in query_lower for word in ['update', 'change', 'reschedule', 'edit', 'modify']):
                return 'update_task'
            else:
                return 'create_task'
        
        # Touchpoint keywords (meeting, call, visit, follow up)
        if any(word in query_lower for word in ['meeting', 'meet', 'call', 'visit', 'follow up', 'followup', 'touchpoint', 'schedule']):
            if 'client' in query_lower or 'with' in query_lower or 'for' in query_lower:
                if any(word in query_lower for word in ['delete', 'remove', 'cancel']):
                    return 'delete_touchpoint'
                elif any(word in query_lower for word in ['update', 'change', 'reschedule', 'edit', 'modify', 'move']):
                    return 'update_touchpoint'
                else:
                    return 'create_touchpoint'
        
        # EBU keywords (business opportunity, investment, SIP, etc.)
        if any(word in query_lower for word in ['ebu', 'business opportunity', 'opportunity', 'sip', 'lumpsum', 'investment', 'renewal']):
            if 'client' in query_lower or 'for' in query_lower:
                if any(word in query_lower for word in ['delete', 'remove', 'cancel']):
                    return 'delete_ebu'
                elif any(word in query_lower for word in ['update', 'change', 'edit', 'modify']):
                    return 'update_ebu'
                else:
                    return 'create_ebu'
        
        # NCA keywords (prospect, lead, new client)
        if any(word in query_lower for word in ['nca', 'prospect', 'lead', 'new client', 'potential client', 'referral']):
            if any(word in query_lower for word in ['delete', 'remove', 'cancel']):
                return 'delete_nca'
            elif any(word in query_lower for word in ['update', 'change', 'edit', 'modify']):
                return 'update_nca'
            else:
                return 'create_nca'
        
        # Client analysis and insights
        analysis_keywords = ['analyze', 'analyse', 'insight', 'tell me about', 'how is', 'what about', 'review', 'gap', 'opportunity']
        if any(word in query_lower for word in analysis_keywords):
            if 'client' in query_lower or 'portfolio' in query_lower:
                return 'client_insight'
        
        # Client search/filter
        if any(word in query_lower for word in ['show', 'list', 'find', 'get', 'दिखाएं', 'दाखवा', 'who', 'which clients']):
            if any(word in query_lower for word in ['client', 'ग्राहक', 'क्लायंट']):
                return 'client_analysis'
        
        # Filter-based queries
        if any(word in query_lower for word in ['sip', 'aum', 'age', 'risk', 'एसआईपी', 'एयूएम', 'dependant', 'term insurance', 'health insurance']):
            return 'client_analysis'
        
        # Finance knowledge questions
        finance_keywords = ['what is', 'how does', 'explain', 'difference between', 'tax', 'ltcg', 'stcg', 'expense ratio', 
                          'nav', 'mutual fund', 'sip', 'swp', 'stp', 'elss', 'ppf', 'nps', 'insurance', 'ulip',
                          'pms', 'aif', 'bond', 'fd', 'market', 'nifty', 'sensex']
        if any(word in query_lower for word in finance_keywords):
            return 'finance_knowledge'
        
        # Recommendation/suggestion queries
        if any(word in query_lower for word in ['suggest', 'recommend', 'what should', 'advice', 'help me', 'how to']):
            return 'recommendation'
        
        # Default to general conversation (AI will handle intelligently)
        return 'general_conversation'
    
    def parse_query_filters(self, query: str) -> Dict[str, Any]:
        """
        Parse filters from natural language query
        
        Args:
            query: User's query
        
        Returns:
            Dictionary of filters
        """
        filters = {}
        query_lower = query.lower()
        
        # Parse SIP filters
        sip_pattern = r'sip\s*(?:>|greater than|above|more than)\s*([\d,]+)'
        sip_match = re.search(sip_pattern, query_lower)
        if sip_match:
            filters['sip_min'] = int(sip_match.group(1).replace(',', ''))
        
        # Parse AUM filters
        aum_pattern = r'aum\s*(?:>|greater than|above|more than)\s*([\d,]+)'
        aum_match = re.search(aum_pattern, query_lower)
        if aum_match:
            filters['aum_min'] = int(aum_match.group(1).replace(',', ''))
        
        # Parse age filters
        age_pattern = r'age\s*(?:>|greater than|above|more than)\s*(\d+)'
        age_match = re.search(age_pattern, query_lower)
        if age_match:
            filters['age_min'] = int(age_match.group(1))
        
        # Parse risk profile
        if 'aggressive' in query_lower:
            filters['risk_profile'] = 'Aggressive'
        elif 'conservative' in query_lower:
            filters['risk_profile'] = 'Conservative'
        elif 'moderate' in query_lower:
            filters['risk_profile'] = 'Moderate'
        
        # Parse location/area
        area_pattern = r'(?:in|from|at)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)'
        area_match = re.search(area_pattern, query)
        if area_match:
            filters['area'] = area_match.group(1)
        
        return filters
    
    async def fetch_clients_with_filters(self, filters: Dict[str, Any]) -> List[Dict[str, Any]]:
        """
        Fetch clients from Supabase with filters
        
        Args:
            filters: Filter dictionary
        
        Returns:
            List of matching clients
        """
        if not self.supabase_service:
            return []
        
        try:
            query = self.supabase_service.client.from_('clients').select('*')
            
            # Apply MFD user filter
            if self.mfd_user_id:
                query = query.eq('assigned_mfd_user_id', self.mfd_user_id)
            
            # Apply filters
            if filters.get('sip_min'):
                query = query.gte('sip_amount', filters['sip_min'])
            if filters.get('aum_min'):
                query = query.gte('aum', filters['aum_min'])
            if filters.get('age_min'):
                query = query.gte('age', filters['age_min'])
            if filters.get('risk_profile'):
                query = query.eq('risk_profile', filters['risk_profile'])
            if filters.get('area'):
                query = query.ilike('area', f'%{filters["area"]}%')
            
            response = query.execute()
            return response.data if response.data else []
            
        except Exception as e:
            logger.error(f"Error fetching clients: {e}")
            return []
    
    def get_system_prompt(self, language: str = 'en-IN') -> str:
        """
        Get language-specific system prompt for Shardul with full financial knowledge
        
        Args:
            language: Language code (en-IN, hi-IN, mr-IN, gu-IN)
        
        Returns:
            System prompt in specified language
        """
        base_prompt = f"""You are Shardul AI, an expert financial advisor assistant for Mutual Fund Distributors (MFDs).

{FINANCE_KNOWLEDGE}

## YOUR CAPABILITIES:
1. **Create Entities**: Tasks, EBUs (Existing Business Updates), NCAs (New Client Acquisitions), Touchpoints
2. **Answer Finance Questions**: Any question about mutual funds, insurance, investments, tax, compliance
3. **Analyze Clients**: Provide smart insights about client portfolios, gaps, and opportunities
4. **Give Recommendations**: Actionable advice based on client data and market conditions

## HOW TO RESPOND:
- Be SPECIFIC and ACTIONABLE - don't give generic advice
- When asked to create something, extract details and create it
- When asked finance questions, give expert-level answers
- When analyzing clients, provide gap analysis and next steps
- Always end with a clear ACTION the advisor should take
- Keep responses focused and practical

## ENTITY CREATION:
When user says "create task/EBU/NCA/touchpoint", extract:
- Task: title, description, due_date, priority (high/normal/low)
- EBU: client_name, product, amount, date, notes
- NCA: prospect_name, age, source, contact, expected_aum
- Touchpoint: client_name, type (call/meeting/email), date, notes

Respond in the same language as the user's query."""
        
        language_suffix = {
            'en-IN': "\nRespond in English.",
            'hi-IN': "\nहिंदी में उत्तर दें।",
            'mr-IN': "\nमराठीत उत्तर द्या।",
            'gu-IN': "\nગુજરાતીમાં જવાબ આપો।"
        }
        
        return base_prompt + language_suffix.get(language, language_suffix['en-IN'])
    
    def get_welcome_message(self, language: str = 'en-IN') -> str:
        """
        Get welcome message in specified language
        
        Args:
            language: Language code
        
        Returns:
            Welcome message
        """
        messages = {
            'en-IN': """👋 Hello! I'm Shardul AI, your intelligent assistant.

I can help you with:
• Finding clients (e.g., "Show me clients with SIP > 10000")
• Creating tasks, EBUs, NCAs, and touchpoints
• Analyzing your business data
• Answering questions about your clients

How can I assist you today?""",
            
            'hi-IN': """👋 नमस्ते! मैं शारदुल AI हूं, आपका intelligent assistant।

मैं इन चीजों में आपकी मदद कर सकता हूं:
• ग्राहक खोजना (जैसे, "10000 से ज्यादा SIP वाले clients दिखाएं")
• Tasks, EBUs, NCAs और touchpoints बनाना
• आपके business data का विश्लेषण करना
• आपके ग्राहकों के बारे में सवालों के जवाब देना

आज मैं आपकी कैसे मदद कर सकता हूं?""",
            
            'mr-IN': """👋 नमस्कार! मी शारदुल AI आहे, तुमचा intelligent assistant।

मी या गोष्टींमध्ये तुम्हाला मदत करू शकतो:
• ग्राहक शोधणे (उदा., "10000 पेक्षा जास्त SIP असलेले clients दाखवा")
• Tasks, EBUs, NCAs आणि touchpoints तयार करणे
• तुमच्या business data चे विश्लेषण करणे
• तुमच्या ग्राहकांबद्दलच्या प्रश्नांची उत्तरे देणे

आज मी तुमची कशी मदत करू शकतो?""",
            
            'gu-IN': """👋 નમસ્તે! હું શારદુલ AI છું, તમારો intelligent assistant।

હું આ બાબતોમાં તમને મદદ કરી શકું છું:
• ક્લાયન્ટ શોધવા (દા.ત., "10000થી વધુ SIP વાળા clients બતાવો")
• Tasks, EBUs, NCAs અને touchpoints બનાવવા
• તમારા business data નું વિશ્લેષણ કરવું
• તમારા ક્લાયન્ટ્સ વિશેના પ્રશ્નોના જવાબ આપવા

આજે હું તમારી કેવી રીતે મદદ કરી શકું?"""
        }
        
        return messages.get(language, messages['en-IN'])
    
    async def process_query(
        self,
        query: str,
        language: str = 'en-IN',
        conversation_history: Optional[List[Dict[str, str]]] = None
    ) -> Dict[str, Any]:
        """
        Process user query and generate response
        Now with memory - remembers past conversations!
        
        Args:
            query: User's query
            language: Language code
            conversation_history: Previous conversation messages
        
        Returns:
            Response dictionary with text, intent, and any extracted data
        """
        intent = self.detect_intent(query)
        response = {
            'intent': intent,
            'language': language,
            'suggest_campaign': False,
            'campaign_data': None,
            'extracted_data': {},
            'memory_context': None  # Include memory info in response
        }
        
        # Load memory context for this MFD
        memory_context = ""
        if self.mfd_user_id and self.memory:
            try:
                memory_context = self.memory.get_context_for_prompt(self.mfd_user_id)
                greeting_context = self.memory.get_greeting_context(self.mfd_user_id)
                if memory_context:
                    logger.info(f"Loaded memory context for MFD {self.mfd_user_id}")
            except Exception as e:
                logger.warning(f"Could not load memory: {e}")
        
        # Handle first message - personalized based on memory
        if not conversation_history or len(conversation_history) == 0:
            welcome = self.get_welcome_message(language)
            
            # Add personalization if returning user
            if self.mfd_user_id and self.memory:
                mfd_memory = self.memory.get_mfd_memory(self.mfd_user_id)
                if mfd_memory["total_conversations"] > 0:
                    welcome = f"👋 Welcome back! {welcome}"
            
            response['text'] = welcome
            return response
        
        # Handle client analysis queries
        if intent == 'client_analysis':
            filters = self.parse_query_filters(query)
            clients = await self.fetch_clients_with_filters(filters)
            
            # Check if this is a filtered query (has specific criteria) - NOT just "show all clients"
            has_meaningful_filters = bool(filters) and len(filters) > 0
            is_opportunity_query = self._is_opportunity_query(query)
            
            if clients:
                # Format client details
                client_details = self._format_client_details(clients[:10], query)
                
                # Generate conversational response
                if self.openai_service:
                    system_prompt = self.get_system_prompt(language)
                    user_prompt = f"User asked: '{query}'\n\nI found {len(clients)} clients:\n{client_details}\n\nProvide a helpful response."
                    
                    ai_response = await self.openai_service.chat_completion(
                        messages=[{"role": "user", "content": user_prompt}],
                        system_prompt=system_prompt
                    )
                    response['text'] = ai_response or f"Found {len(clients)} clients matching your criteria."
                else:
                    response['text'] = f"Found {len(clients)} clients matching your criteria:\n\n{client_details}"
                
                # ONLY suggest campaign when:
                # 1. There are meaningful filters (not just all clients)
                # 2. OR it's an opportunity query (clients without X, clients who need Y)
                # 3. AND we have a reasonable number (10-200 clients, not all 582!)
                if (has_meaningful_filters or is_opportunity_query) and 10 <= len(clients) <= 200:
                    response['suggest_campaign'] = True
                    response['campaign_data'] = {
                        'target_clients': [self._extract_client_data(c) for c in clients[:50]],
                        'filter_count': len(clients),
                        'conditions': query
                    }
            else:
                response['text'] = self._get_no_results_message(language)
        
        # Handle task/EBU/NCA/touchpoint CRUD operations
        elif intent.startswith('create_') or intent.startswith('update_') or intent.startswith('delete_'):
            response_text = await self._handle_entity_operation(query, intent, language)
            response['text'] = response_text
        
        # Handle client insight requests
        elif intent == 'client_insight':
            response['text'] = await self._analyze_client(query, language)
        
        # Handle finance knowledge questions
        elif intent == 'finance_knowledge':
            response['text'] = await self._answer_finance_question(query, language)
        
        # Handle recommendation requests
        elif intent == 'recommendation':
            response['text'] = await self._generate_recommendation(query, language)
        
        # Handle general conversation (including complex queries)
        else:
            if self.openai_service:
                response['text'] = await self._generate_conversational_response(
                    query, language, conversation_history
                )
            else:
                response['text'] = self._get_fallback_response(language)
        
        # Save conversation to memory
        if self.mfd_user_id and self.memory and response.get('text'):
            try:
                # Extract entities mentioned (client names)
                entities = self._extract_entities_from_query(query)
                
                self.memory.add_conversation(
                    mfd_user_id=self.mfd_user_id,
                    user_message=query,
                    shardul_response=response['text'],
                    intent=intent,
                    entities_mentioned=entities
                )
                
                # Record entity operations if successful
                if '✅' in response.get('text', ''):
                    if intent.startswith('create_'):
                        entity_type = intent.replace('create_', '') + 's'  # tasks, touchpoints, etc.
                        self.memory.record_entity_created(self.mfd_user_id, entity_type)
                
                logger.info(f"Saved conversation to memory for MFD {self.mfd_user_id}")
            except Exception as e:
                logger.warning(f"Could not save to memory: {e}")
        
        return response
    
    def _extract_entities_from_query(self, query: str) -> List[str]:
        """Extract client/entity names from query for memory tracking"""
        entities = []
        
        # Look for capitalized names (potential client names)
        name_pattern = r'\b([A-Z][a-z]+(?:\s+[A-Z][a-z]+)+)\b'
        matches = re.findall(name_pattern, query)
        entities.extend(matches)
        
        # Also check for ALL CAPS names
        caps_pattern = r'\b([A-Z]{2,}(?:\s+[A-Z]{2,})+)\b'
        caps_matches = re.findall(caps_pattern, query)
        entities.extend([m.title() for m in caps_matches])
        
        return list(set(entities))  # Remove duplicates
    
    def _format_client_details(self, clients: List[Dict], query: str) -> str:
        """Format client details based on query context"""
        query_lower = query.lower()
        details = []
        
        for client in clients:
            name = client.get('name', 'Unknown')
            parts = []
            
            if 'aum' in query_lower and client.get('aum'):
                parts.append(f"AUM: ₹{client['aum']:,.0f}")
            if 'sip' in query_lower and client.get('sip_amount'):
                parts.append(f"SIP: ₹{client['sip_amount']:,.0f}")
            if 'age' in query_lower and client.get('age'):
                parts.append(f"Age: {client['age']}")
            
            if parts:
                details.append(f"• {name} ({', '.join(parts)})")
            else:
                details.append(f"• {name}")
        
        return '\n'.join(details)
    
    def _extract_client_data(self, client: Dict) -> Dict:
        """Extract relevant client data for campaigns"""
        return {
            'id': client.get('id'),
            'name': client.get('name', 'Unknown'),
            'age': client.get('age'),
            'aum': client.get('aum'),
            'sip_amount': client.get('sip_amount')
        }
    
    def _get_no_results_message(self, language: str) -> str:
        """Get no results message in specified language"""
        messages = {
            'en-IN': "I couldn't find any clients matching your criteria. Try adjusting your filters.",
            'hi-IN': "मुझे आपकी criteria से match करने वाला कोई ग्राहक नहीं मिला।",
            'mr-IN': "मला तुमच्या criteria शी जुळणारे कोणतेही क्लायंट सापडले नाहीत।",
            'gu-IN': "મને તમારી criteria સાથે મેળ ખાતા કોઈ client મળ્યો નથી।"
        }
        return messages.get(language, messages['en-IN'])
    
    def _is_opportunity_query(self, query: str) -> bool:
        """Check if query is about identifying opportunities (clients who need something)"""
        query_lower = query.lower()
        
        # Opportunity keywords - clients who are MISSING something or NEED something
        opportunity_patterns = [
            'without', 'no ', 'missing', 'don\'t have', 'doesn\'t have',
            'need', 'require', 'gap', 'opportunity', 'upsell', 'cross-sell',
            'haven\'t', 'hasn\'t', 'zero', 'low ', 'below', 'under',
            'no term', 'no health', 'no insurance', 'no sip', 'no aum',
            'बिना', 'नहीं है', 'कम', 'शून्य',  # Hindi
        ]
        
        return any(pattern in query_lower for pattern in opportunity_patterns)
    
    def _get_fallback_response(self, language: str) -> str:
        """Get fallback response when AI is not available"""
        responses = {
            'en-IN': "I understand! How can I assist you today?",
            'hi-IN': "मैं समझ गया! आज मैं आपकी कैसे सहायता कर सकता हूं?",
            'mr-IN': "मला समजले! आज मी तुमची कशी मदत करू शकतो?",
            'gu-IN': "હું સમજી ગયો! આજે હું તમારી કેવી રીતે સહાય કરી શકું?"
        }
        return responses.get(language, responses['en-IN'])
    
    async def _handle_entity_operation(self, query: str, intent: str, language: str) -> str:
        """Handle CRUD operations for tasks, EBUs, NCAs, touchpoints using EntityManager"""
        
        if not self.entity_manager:
            return "❌ Not authenticated. Please log in again."
        
        # Parse intent: action_entity (e.g., create_task, update_touchpoint, delete_ebu)
        parts = intent.split('_', 1)
        action = parts[0] if len(parts) > 0 else 'create'
        entity_type = parts[1] if len(parts) > 1 else 'task'
        
        logger.info(f"Entity operation: {action} {entity_type}")
        
        # Extract entity data using OpenAI
        entity_data = await self._extract_entity_data(query, entity_type, action)
        
        if not entity_data:
            return f"❌ I couldn't understand the request. Please be more specific about the {entity_type}."
        
        logger.info(f"Extracted entity data: {entity_data}")
        
        # Route to appropriate EntityManager method
        success, message = False, "Operation not supported"
        
        if action == 'create':
            if entity_type == 'task':
                success, message = await self.entity_manager.create_task(entity_data)
            elif entity_type == 'touchpoint':
                success, message = await self.entity_manager.create_touchpoint(entity_data)
            elif entity_type == 'ebu':
                success, message = await self.entity_manager.create_ebu(entity_data)
            elif entity_type == 'nca':
                success, message = await self.entity_manager.create_nca(entity_data)
        
        elif action == 'update':
            entity_id = entity_data.get('id', '')
            if not entity_id:
                return f"❌ Please specify which {entity_type} to update (by name or ID)."
            if entity_type == 'task':
                success, message = await self.entity_manager.update_task(entity_id, entity_data)
            elif entity_type == 'touchpoint':
                success, message = await self.entity_manager.update_touchpoint(entity_id, entity_data)
            elif entity_type == 'ebu':
                success, message = await self.entity_manager.update_ebu(entity_id, entity_data)
            elif entity_type == 'nca':
                success, message = await self.entity_manager.update_nca(entity_id, entity_data)
        
        elif action == 'delete':
            entity_id = entity_data.get('id', '')
            if not entity_id:
                return f"❌ Please specify which {entity_type} to delete (by name or ID)."
            if entity_type == 'task':
                success, message = await self.entity_manager.delete_task(entity_id)
            elif entity_type == 'touchpoint':
                success, message = await self.entity_manager.delete_touchpoint(entity_id)
            elif entity_type == 'ebu':
                success, message = await self.entity_manager.delete_ebu(entity_id)
            elif entity_type == 'nca':
                success, message = await self.entity_manager.delete_nca(entity_id)
        
        return message
    
    async def _extract_entity_data(self, query: str, entity_type: str, action: str) -> Optional[Dict]:
        """Extract entity data from natural language query using OpenAI"""
        
        if not self.openai_service:
            return self._extract_entity_data_fallback(query, entity_type)
        
        # Build extraction prompt based on entity type
        if entity_type == 'task':
            template = '{"title": "TASK_DESCRIPTION", "due_date": "tomorrow", "priority": "normal"}'
            fields = "title (what to do), due_date (when - tomorrow/today/next week/specific date), priority (normal/high)"
        elif entity_type == 'touchpoint':
            template = '{"client_name": "CLIENT_NAME", "title": "Meeting Title", "date": "tomorrow", "type": "call"}'
            fields = "client_name (who), title (meeting purpose), date (when), type (call/meeting/visit/email)"
        elif entity_type == 'ebu':
            template = '{"client_name": "CLIENT_NAME", "product": "SIP", "amount": 0, "date": "today"}'
            fields = "client_name (who), product (SIP/Lumpsum/Insurance/etc), amount (number), date (when)"
        elif entity_type == 'nca':
            template = '{"prospect_name": "PROSPECT_NAME", "source": "Referral", "contact": "", "date": "today"}'
            fields = "prospect_name (who), source (where from), contact (phone), date (when)"
        else:
            return None
        
        extraction_prompt = f"""Extract {entity_type} details from this request.
User said: "{query}"

IMPORTANT RULES:
1. Extract the actual name mentioned (remove "the client", "client", etc. - just the person's name)
2. For dates: "tomorrow" stays "tomorrow", "today" stays "today", specific dates as YYYY-MM-DD
3. Infer missing fields from context
4. If user says "meeting" or "call" with a client, it's a touchpoint
5. If user mentions SIP/investment/insurance opportunity, it's an EBU

Extract these fields: {fields}
Return ONLY this JSON format: {template}"""

        response = await self.openai_service.chat_completion(
            messages=[{"role": "user", "content": extraction_prompt}],
            system_prompt="You are a JSON extractor. Return ONLY valid JSON, no explanations. Clean client names - remove 'the client' or 'client' prefixes.",
            temperature=0.1,
            max_tokens=200
        )
        
        if response:
            try:
                # Clean response
                clean = response.strip()
                if clean.startswith('```'):
                    clean = clean.split('```')[1]
                    if clean.startswith('json'):
                        clean = clean[4:]
                
                match = re.search(r'\{.*\}', clean, re.DOTALL)
                if match:
                    data = json.loads(match.group())
                    
                    # Validate we have required data
                    if entity_type == 'task' and data.get('title') and data['title'] != 'TASK_DESCRIPTION':
                        return data
                    elif entity_type in ['touchpoint', 'ebu'] and data.get('client_name') and data['client_name'] != 'CLIENT_NAME':
                        return data
                    elif entity_type == 'nca' and data.get('prospect_name') and data['prospect_name'] != 'PROSPECT_NAME':
                        return data
                        
            except json.JSONDecodeError as e:
                logger.error(f"JSON parse error: {e}")
        
        # Fallback to simple extraction
        return self._extract_entity_data_fallback(query, entity_type)
    
    def _extract_entity_data_fallback(self, query: str, entity_type: str) -> Optional[Dict]:
        """Fallback extraction using regex patterns"""
        
        # Extract client/person name using patterns
        name_patterns = [
            r'(?:for|with|about)\s+([A-Z][A-Za-z]+(?:\s+[A-Z][A-Za-z]+)*)',
            r'([A-Z][A-Z\s]+[A-Z])',  # ALL CAPS
            r'client\s+([A-Z][A-Za-z]+(?:\s+[A-Z][A-Za-z]+)*)',
        ]
        
        name = None
        for pattern in name_patterns:
            match = re.search(pattern, query)
            if match:
                candidate = match.group(1).strip()
                # Filter out common words
                if candidate.upper() not in ['TOMORROW', 'TODAY', 'MEETING', 'CALL', 'TASK', 'SIP', 'CLIENT', 'THE CLIENT']:
                    name = candidate
                    break
        
        if not name:
            return None
        
        # Build entity data based on type
        if entity_type == 'task':
            return {'title': f'Follow up with {name}', 'due_date': 'tomorrow', 'priority': 'normal'}
        elif entity_type == 'touchpoint':
            return {'client_name': name, 'title': 'Follow up', 'date': 'tomorrow', 'type': 'call'}
        elif entity_type == 'ebu':
            return {'client_name': name, 'product': 'SIP', 'amount': 0, 'date': 'today'}
        elif entity_type == 'nca':
            return {'prospect_name': name, 'source': '', 'date': 'today'}
        
        return None
    
    # Keep old method name for backward compatibility
    async def _handle_entity_creation(self, query: str, intent: str, language: str) -> str:
        """Backward compatibility wrapper - routes to _handle_entity_operation"""
        return await self._handle_entity_operation(query, intent, language)
    
    def _extract_client_name_simple(self, query: str) -> Optional[str]:
        """Simple extraction of client name from query using patterns"""
        # Look for names in ALL CAPS or Title Case
        patterns = [
            r'(?:for|about|with|to)\s+([A-Z][A-Za-z]+(?:\s+[A-Z][A-Za-z]+)*)',  # "for John Smith"
            r'([A-Z][A-Z\s]+[A-Z])',  # "JOHN SMITH" all caps
            r'client\s+([A-Z][A-Za-z]+(?:\s+[A-Z][A-Za-z]+)*)',  # "client John"
        ]
        
        for pattern in patterns:
            match = re.search(pattern, query)
            if match:
                name = match.group(1).strip()
                # Filter out common words that aren't names
                if name.upper() not in ['TOMORROW', 'TODAY', 'MEETING', 'CALL', 'EMAIL', 'TASK', 'TOUCHPOINT', 'EBU', 'NCA']:
                    return name
        
        return None
    
    async def _create_entity_in_db(self, intent: str, entity_data: Dict, language: str) -> str:
        """Create entity in Supabase database"""
        if not self.supabase_service:
            return "Database not available. Cannot create entity."
        
        try:
            import uuid
            from datetime import datetime
            import pytz
            
            entity_id = f"{intent.replace('create_', '')}_{uuid.uuid4().hex[:12]}"
            
            if intent == 'create_task':
                # Create task - MUST have assigned_mfd_user_id for UI to show
                description = entity_data.get('description', 'Task')
                date_str = self._parse_date(entity_data.get('due_date', 'tomorrow'))
                priority = entity_data.get('priority', 'normal').lower()
                client_name = entity_data.get('client_name', '')
                
                # Map priority to match Flutter format
                priority_mapped = 'priority' if priority in ['high', 'urgent', 'p0', 'p1'] else 'normal'
                
                task_data = {
                    'id': entity_id,
                    'title': (description[:100] if description else 'Task').strip(),
                    'description': description or '',
                    'due_date': date_str,
                    'status': 'pending',
                    'priority': priority_mapped,
                    'is_all_day': False,
                }
                
                # CRITICAL: Must set assigned_mfd_user_id for task to show in Broker Diary
                if self.mfd_user_id:
                    task_data['assigned_mfd_user_id'] = self.mfd_user_id
                else:
                    return "❌ Cannot create task: User not authenticated"
                
                logger.info(f"Inserting task: {task_data}")
                # Use 'tasks_new' table - that's what exists in the database!
                result = self.supabase_service.client.table('tasks_new').insert(task_data).execute()
                logger.info(f"Task insert result: data={result.data}")
                
                client_part = f" for **{client_name}**" if client_name else ""
                if result.data:
                    return f"✅ Task created!\n\n📋 **{description}**{client_part}\n📆 Due: {date_str}\n🔥 Priority: {priority.title()}\n\n*Shows in Broker Diary Dashboard*"
                else:
                    return f"❌ Failed to create task. Please try again."
            
            elif intent == 'create_ebu':
                # Create EBU (Existing Business Update) - compatible with MoM approach
                import uuid
                
                client_name = entity_data.get('client_name', '')
                client_id = self._get_client_id(client_name)
                
                if not client_id:
                    return f"❌ Could not find client '{client_name}'. Please check the spelling."
                
                product = entity_data.get('product', 'SIP')
                amount = entity_data.get('amount', 0)
                date_str = self._parse_date(entity_data.get('date', 'tomorrow'))
                
                # Match MoM format for EBUs - MUST set assigned_mfd_user_id for RLS!
                ebu_data = {
                    'id': f"ebu_{uuid.uuid4().hex[:12]}",  # Generate unique ID
                    'client_id': client_id,  # Required for UI to show in client profile
                    'product': product,
                    'amount': amount if amount else 0,
                    'date': date_str,
                    'status': 'followup',
                    'business_opportunity_opened': True,  # Like MoM does
                    'notes': entity_data.get('notes', '') or f'Created via Shardul AI',
                    'created_at': datetime.now(pytz.timezone("Asia/Kolkata")).isoformat(),
                }
                
                # CRITICAL: Must set assigned_mfd_user_id for RLS to allow user to see it
                if self.mfd_user_id:
                    ebu_data['assigned_mfd_user_id'] = self.mfd_user_id
                else:
                    return "❌ Cannot create EBU: User not authenticated"
                
                logger.info(f"Inserting EBU: {ebu_data}")
                result = self.supabase_service.client.table('ebu').insert(ebu_data).execute()
                logger.info(f"EBU insert result: data={result.data}, count={getattr(result, 'count', None)}")
                
                amount_str = f"₹{amount:,.0f}" if amount else "TBD"
                if result.data:
                    return f"✅ EBU created!\n\n💼 **{product}** for **{client_name}**\n💰 Amount: {amount_str}\n📆 Date: {date_str}\n\n*Shows in Client Profile → EBU & Broker Diary*"
                else:
                    return f"❌ Failed to create EBU. Please try again."
            
            elif intent == 'create_nca':
                # Create NCA (New Client Acquisition / Prospect)
                prospect_name = entity_data.get('prospect_name', '')
                date_str = self._parse_date(entity_data.get('date', entity_data.get('follow_up_date', 'tomorrow')))
                source = entity_data.get('source', '')
                contact = entity_data.get('contact', '')
                
                # NCA requires client_id - use the entity_id as client_id for prospects
                nca_data = {
                    'id': entity_id,
                    'client_id': entity_id,  # For prospects, use same ID
                    'prospect_name': prospect_name,
                    'source': source,
                    'contact': contact,
                    'date': date_str,
                    'amount': 0,  # Required field
                    'status': 'followup',
                }
                
                if self.mfd_user_id:
                    nca_data['assigned_mfd_user_id'] = self.mfd_user_id
                
                result = self.supabase_service.client.table('nca').insert(nca_data).execute()
                
                return f"✅ NCA/Prospect created!\n\n👤 **{prospect_name}**\n📆 Follow-up: {date_str}"
            
            elif intent == 'create_touchpoint':
                # Create touchpoint (compatible with MoM approach)
                import uuid
                
                client_name = entity_data.get('client_name', '')
                client_id = self._get_client_id(client_name)
                
                if not client_id:
                    return f"❌ Could not find client '{client_name}' in your database. Please check the spelling or add them first."
                
                title = entity_data.get('title', 'Follow up')
                date_str = self._parse_date(entity_data.get('date', 'tomorrow'))
                tp_type = entity_data.get('type', 'call')
                
                # Match MoM format for touchpoints - MUST set assigned_mfd_user_id for RLS!
                touchpoint_data = {
                    'id': f"tp_{uuid.uuid4().hex[:12]}",  # Generate unique ID
                    'client_id': client_id,  # Required for UI to show in client profile
                    'title': title if title else 'Follow up',
                    'date': f"{date_str}T00:00:00",  # Match MoM format
                    'type': tp_type,
                    'notes': entity_data.get('notes', '') or f'Created via Shardul AI',
                    'status': 'scheduled',
                    'created_at': datetime.now(pytz.timezone("Asia/Kolkata")).isoformat(),
                }
                
                # CRITICAL: Must set assigned_mfd_user_id for RLS to allow user to see it
                if self.mfd_user_id:
                    touchpoint_data['assigned_mfd_user_id'] = self.mfd_user_id
                else:
                    return "❌ Cannot create touchpoint: User not authenticated"
                
                logger.info(f"Inserting touchpoint: {touchpoint_data}")
                result = self.supabase_service.client.table('touchpoints').insert(touchpoint_data).execute()
                logger.info(f"Touchpoint insert result: data={result.data}, count={getattr(result, 'count', None)}")
                
                # Success - Supabase may return empty data due to RLS but insert still works
                return f"✅ Touchpoint created!\n\n📅 **{title}** with **{client_name}**\n📆 Date: {date_str}\n📞 Type: {tp_type}\n\n*Shows in Client Profile → Touchpoints & Broker Diary*"
            
        except Exception as e:
            logger.error(f"Error creating entity: {e}")
            return f"Error creating entity: {str(e)}"
        
        return "Entity creation initiated."
    
    def _parse_date(self, date_str: str) -> str:
        """Parse natural language date to ISO format"""
        from datetime import datetime, timedelta
        import pytz
        
        if not date_str:
            return datetime.now(pytz.timezone("Asia/Kolkata")).strftime("%Y-%m-%d")
        
        date_str_lower = date_str.lower().strip()
        IST = pytz.timezone("Asia/Kolkata")
        today = datetime.now(IST)
        
        if "tomorrow" in date_str_lower:
            return (today + timedelta(days=1)).strftime("%Y-%m-%d")
        elif "today" in date_str_lower:
            return today.strftime("%Y-%m-%d")
        elif "next week" in date_str_lower:
            return (today + timedelta(days=7)).strftime("%Y-%m-%d")
        
        # Try to parse as ISO date
        try:
            if re.match(r'^\d{4}-\d{2}-\d{2}$', date_str):
                return date_str
            parsed = datetime.strptime(date_str, '%Y-%m-%d')
            return parsed.strftime('%Y-%m-%d')
        except:
            return today.strftime("%Y-%m-%d")
    
    def _get_client_id(self, client_name: str) -> Optional[str]:
        """Get client ID from client name (case-insensitive search)"""
        if not client_name or not self.supabase_service:
            return None
        
        try:
            # First try exact match
            result = self.supabase_service.client.from_('clients').select('id, name')
            
            # Filter by MFD user if available
            if self.mfd_user_id:
                result = result.eq('assigned_mfd_user_id', self.mfd_user_id)
            
            # Use ilike for case-insensitive partial match
            result = result.ilike('name', f'%{client_name}%').limit(1).execute()
            
            if result.data and len(result.data) > 0:
                logger.info(f"Found client: {result.data[0]['name']} for search: {client_name}")
                return result.data[0]['id']
            
            # If not found with partial match, try cleaning the name
            clean_name = client_name.strip().upper()
            result = self.supabase_service.client.from_('clients').select('id, name')
            if self.mfd_user_id:
                result = result.eq('assigned_mfd_user_id', self.mfd_user_id)
            result = result.ilike('name', f'%{clean_name}%').limit(1).execute()
            
            if result.data and len(result.data) > 0:
                logger.info(f"Found client (cleaned): {result.data[0]['name']} for search: {clean_name}")
                return result.data[0]['id']
                
        except Exception as e:
            logger.warning(f"Could not find client {client_name}: {e}")
        
        logger.warning(f"No client found matching: {client_name}")
        return None
    
    def _get_last_extracted_data(self, query: str, intent: str) -> Dict:
        """Get last extracted entity data (for backward compat)"""
        # Return last extracted data if available
        return getattr(self, '_last_extracted_data', {})
    
    async def _analyze_client(self, query: str, language: str) -> str:
        """Analyze a specific client and provide insights"""
        if not self.openai_service:
            return "AI service not available for client analysis."
        
        # Extract client name from query
        client_name = self._extract_client_name(query)
        
        if not client_name:
            return "Please specify which client you'd like me to analyze. For example: 'Analyze client Rahul Sharma' or 'Tell me about Priya's portfolio'"
        
        # Fetch client data
        client_data = await self._fetch_client_details(client_name)
        
        if not client_data:
            return f"I couldn't find a client named '{client_name}'. Please check the name and try again."
        
        # Build comprehensive analysis prompt
        client_info = f"""
Client: {client_data.get('name', 'Unknown')}
Age: {client_data.get('age', 'N/A')}
Risk Profile: {client_data.get('risk_profile', 'N/A')}
AUM: ₹{client_data.get('aum', 0):,.0f}
SIP Amount: ₹{client_data.get('sip_amount', 0):,.0f}
Dependants: {client_data.get('dependants', 'N/A')}
Occupation: {client_data.get('occupation', 'N/A')}
Income Group: {client_data.get('income_group', 'N/A')}
Term Insurance: ₹{client_data.get('term', 0):,.0f}
Health Insurance: ₹{client_data.get('health', 0):,.0f}
"""
        
        analysis_prompt = CLIENT_INSIGHT_PROMPT.format(client_data=client_info)
        
        response = await self.openai_service.chat_completion(
            messages=[{"role": "user", "content": analysis_prompt}],
            system_prompt=self.get_system_prompt(language),
            temperature=0.7,
            max_tokens=800
        )
        
        return response or "Unable to analyze client at this time."
    
    async def _answer_finance_question(self, query: str, language: str) -> str:
        """Answer finance-related questions with expert knowledge"""
        if not self.openai_service:
            return "AI service not available."
        
        prompt = f"""As a financial expert, answer this question comprehensively but concisely:

Question: {query}

Provide:
1. Clear, accurate answer
2. Practical examples if helpful
3. Any important caveats or considerations
4. Actionable takeaway for an MFD advisor"""
        
        response = await self.openai_service.chat_completion(
            messages=[{"role": "user", "content": prompt}],
            system_prompt=self.get_system_prompt(language),
            temperature=0.5,
            max_tokens=600
        )
        
        return response or "Unable to answer your question at this time."
    
    async def _generate_recommendation(self, query: str, language: str) -> str:
        """Generate actionable recommendations based on query context"""
        if not self.openai_service:
            return "AI service not available for recommendations."
        
        # Check if query mentions a specific client
        client_name = self._extract_client_name(query)
        client_context = ""
        
        if client_name:
            client_data = await self._fetch_client_details(client_name)
            if client_data:
                client_context = f"""
Client Context:
- Name: {client_data.get('name')}
- Age: {client_data.get('age')}
- AUM: ₹{client_data.get('aum', 0):,.0f}
- SIP: ₹{client_data.get('sip_amount', 0):,.0f}
- Risk: {client_data.get('risk_profile')}
"""
        
        prompt = f"""Based on this request, provide specific, actionable recommendations:

Request: {query}
{client_context}

Provide:
1. 3-5 specific recommendations
2. Priority order (what to do first)
3. Expected outcome/benefit
4. Any risks or considerations"""
        
        response = await self.openai_service.chat_completion(
            messages=[{"role": "user", "content": prompt}],
            system_prompt=self.get_system_prompt(language),
            temperature=0.6,
            max_tokens=600
        )
        
        return response or "Unable to generate recommendations at this time."
    
    def _extract_client_name(self, query: str) -> Optional[str]:
        """Extract client name from query using patterns"""
        patterns = [
            r"(?:analyze|analyse|review|tell me about|how is|what about)\s+(?:client\s+)?([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)",
            r"(?:for|about)\s+(?:client\s+)?([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)",
            r"([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)'s\s+(?:portfolio|profile|account)",
        ]
        
        for pattern in patterns:
            match = re.search(pattern, query, re.IGNORECASE)
            if match:
                return match.group(1).strip()
        
        return None
    
    async def _fetch_client_details(self, client_name: str) -> Optional[Dict]:
        """Fetch detailed client info from database"""
        if not self.supabase_service or not client_name:
            return None
        
        try:
            query = self.supabase_service.client.from_('clients').select('*').ilike('name', f'%{client_name}%')
            
            if self.mfd_user_id:
                query = query.eq('assigned_mfd_user_id', self.mfd_user_id)
            
            result = query.limit(1).execute()
            
            if result.data and len(result.data) > 0:
                return result.data[0]
        except Exception as e:
            logger.error(f"Error fetching client details: {e}")
        
        return None

    async def _generate_conversational_response(
        self,
        query: str,
        language: str,
        conversation_history: List[Dict]
    ) -> str:
        """Generate conversational response using AI - with memory context!"""
        if not self.openai_service:
            return self._get_fallback_response(language)
        
        # Build system prompt with memory context
        system_prompt = self.get_system_prompt(language)
        
        # Add memory context if available
        if self.mfd_user_id and self.memory:
            memory_context = self.memory.get_context_for_prompt(self.mfd_user_id)
            if memory_context:
                system_prompt += f"\n\n## MEMORY (What you remember about this advisor):\n{memory_context}"
        
        messages = []
        for msg in conversation_history[-6:]:  # Last 6 messages
            messages.append({
                "role": msg.get('role', 'user'),
                "content": msg.get('content', '')
            })
        messages.append({"role": "user", "content": query})
        
        response = await self.openai_service.chat_completion(
            messages=messages,
            system_prompt=system_prompt
        )
        
        return response or self._get_fallback_response(language)
