"""
WhatsApp messaging service using Facebook Graph API
"""

import logging
import requests
from typing import Dict, Any, Optional

from app.core.config import settings

logger = logging.getLogger(__name__)


class WhatsAppService:
    """Service for sending WhatsApp messages via Facebook Graph API"""
    
    def __init__(self):
        self.api_url = settings.get_whatsapp_api_url()
        self.access_token = settings.WA_ACCESS_TOKEN
    
    def send_message(self, phone_number: str, message: str) -> Dict[str, Any]:
        """
        Send WhatsApp message via Facebook Graph API
        
        Args:
            phone_number: Recipient phone number (with or without country code)
            message: Message text to send
        
        Returns:
            Dictionary with success status and message_id or error
        """
        try:
            if not self.api_url or not self.access_token:
                logger.error("WhatsApp API not configured")
                return {"success": False, "error": "WhatsApp API not configured"}
            
            # Validate phone number
            if not phone_number or len(phone_number) < 10:
                logger.error(f"Invalid phone number: {phone_number}")
                return {"success": False, "error": "Invalid phone number"}
            
            # Format phone number (remove + and spaces, ensure country code)
            formatted_number = phone_number.replace("+", "").replace(" ", "").replace("-", "")
            if not formatted_number.startswith("91"):
                formatted_number = "91" + formatted_number
            
            # Prepare message payload
            payload = {
                "messaging_product": "whatsapp",
                "to": formatted_number,
                "type": "text",
                "text": {"body": message}
            }
            
            headers = {
                "Authorization": f"Bearer {self.access_token}",
                "Content-Type": "application/json"
            }
            
            # Send message
            response = requests.post(self.api_url, json=payload, headers=headers, timeout=30)
            
            if response.status_code == 200:
                response_data = response.json()
                message_id = response_data.get("messages", [{}])[0].get("id")
                logger.info(f"WhatsApp message sent successfully to {phone_number}")
                return {"success": True, "message_id": message_id}
            else:
                logger.error(f"WhatsApp API error: {response.status_code} - {response.text}")
                return {"success": False, "error": f"API error: {response.status_code}"}
                
        except requests.exceptions.Timeout:
            logger.error(f"WhatsApp API timeout for {phone_number}")
            return {"success": False, "error": "API timeout"}
        except Exception as e:
            logger.error(f"WhatsApp error for {phone_number}: {e}")
            return {"success": False, "error": str(e)}
    
    def send_bulk_messages(self, recipients: list[Dict[str, str]], message_template: str) -> Dict[str, Any]:
        """
        Send bulk WhatsApp messages
        
        Args:
            recipients: List of dicts with 'phone' and optional 'name'
            message_template: Message template (can use {name} placeholder)
        
        Returns:
            Dictionary with sent count, failed count, and failed recipients
        """
        sent_count = 0
        failed_count = 0
        failed_recipients = []
        
        for recipient in recipients:
            phone = recipient.get('phone')
            name = recipient.get('name', '')
            
            if not phone:
                failed_count += 1
                failed_recipients.append({"phone": phone, "error": "No phone number"})
                continue
            
            # Format message with name if available
            message = message_template.format(name=name) if name else message_template
            
            result = self.send_message(phone, message)
            
            if result['success']:
                sent_count += 1
            else:
                failed_count += 1
                failed_recipients.append({
                    "phone": phone,
                    "name": name,
                    "error": result.get('error', 'Unknown error')
                })
        
        return {
            "success": True,
            "sent": sent_count,
            "failed": failed_count,
            "total": len(recipients),
            "failed_recipients": failed_recipients
        }