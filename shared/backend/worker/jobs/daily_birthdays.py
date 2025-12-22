"""
Daily birthday messages job
Sends WhatsApp birthday messages to clients whose birthday is today
"""

import logging
from datetime import date

from app.core.supabase_client import get_supabase, SupabaseService
from app.core.communications.whatsapp_service import WhatsAppService
from app.core.communications.email_service import EmailService
from jinja2 import Environment, FileSystemLoader
from pathlib import Path

logger = logging.getLogger(__name__)

# Initialize template environment
template_dir = Path(__file__).parent.parent.parent / "app" / "core" / "communications" / "templates"
if template_dir.exists():
    template_env = Environment(loader=FileSystemLoader(str(template_dir)))
else:
    # Fallback to root templates
    template_env = Environment(loader=FileSystemLoader("templates"))


def send_birthday_messages_job():
    """Background job to send birthday messages"""
    logger.info("🎂 Running scheduled birthday messages job")
    
    try:
        # Initialize services
        supabase_service = SupabaseService(use_admin=True)
        whatsapp_service = WhatsAppService()
        
        # Get today's date
        today = date.today()
        
        # Query clients with birthday today
        # Note: This assumes clients table has a 'dob' (date of birth) field
        # and 'phone' field for WhatsApp
        try:
            clients = supabase_service.client.from_('clients').select('*').execute()
            
            # Filter clients with birthday today
            birthday_clients = []
            for client in clients.data or []:
                dob = client.get('dob')
                if dob:
                    # Parse date and check if month/day matches today
                    try:
                        if isinstance(dob, str):
                            from datetime import datetime
                            dob_date = datetime.fromisoformat(dob.replace('Z', '+00:00')).date()
                        else:
                            dob_date = dob
                        
                        if dob_date.month == today.month and dob_date.day == today.day:
                            birthday_clients.append(client)
                    except Exception as e:
                        logger.warning(f"Error parsing DOB for client {client.get('id')}: {e}")
                        continue
            
            logger.info(f"Found {len(birthday_clients)} clients with birthday today")
            
            # Send birthday messages
            sent_count = 0
            failed_count = 0
            
            for client in birthday_clients:
                try:
                    client_name = client.get('name', 'Client')
                    phone = client.get('phone') or client.get('phone_number')
                    
                    if not phone:
                        logger.warning(f"No phone number for client {client_name}")
                        failed_count += 1
                        continue
                    
                    # Render birthday message template
                    try:
                        message = template_env.get_template("birthday.txt").render(
                            contact=client,
                            advisor_name="Advisor 360"
                        )
                    except Exception as e:
                        logger.warning(f"Template rendering failed, using default: {e}")
                        message = f"🎉 Happy Birthday {client_name}! Wishing you a wonderful year ahead!"
                    
                    # Send WhatsApp message
                    result = whatsapp_service.send_message(phone, message)
                    
                    if result['success']:
                        sent_count += 1
                        logger.info(f"✅ Birthday message sent to {client_name}")
                    else:
                        failed_count += 1
                        logger.error(f"❌ Failed to send birthday message to {client_name}: {result.get('error')}")
                        
                except Exception as e:
                    failed_count += 1
                    logger.error(f"Error processing birthday for client {client.get('name')}: {e}")
            
            logger.info(f"Birthday messages job completed: {sent_count} sent, {failed_count} failed")
            
        except Exception as e:
            logger.error(f"Error querying clients for birthdays: {e}")
            
    except Exception as e:
        logger.error(f"Error in birthday messages job: {e}")
        import traceback
        logger.error(traceback.format_exc())













