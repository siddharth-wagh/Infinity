"""
Email service for sending emails via SMTP
"""

import logging
import smtplib
import time
from typing import Dict, Any, List, Optional
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime

from app.core.config import settings
from jinja2 import Environment, FileSystemLoader
from pathlib import Path

logger = logging.getLogger(__name__)

# Initialize Jinja2 templates
template_dir = Path(__file__).parent / "templates"
if template_dir.exists():
    template_env = Environment(loader=FileSystemLoader(str(template_dir)))
else:
    # Fallback to root templates directory
    template_env = Environment(loader=FileSystemLoader("templates"))


class EmailService:
    """Service for sending emails via SMTP"""
    
    def __init__(self):
        self.smtp_host = settings.SMTP_HOST
        self.smtp_port = settings.SMTP_PORT
        self.smtp_user = settings.SMTP_USER
        self.smtp_pass = settings.SMTP_PASS
        self.use_tls = settings.SMTP_USE_TLS
    
    def send_email(
        self,
        to: str,
        subject: str,
        html_content: str,
        from_email: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Send email via SMTP with comprehensive error handling
        
        Args:
            to: Recipient email address
            subject: Email subject
            html_content: HTML email body
            from_email: Sender email (defaults to SMTP_USER)
        
        Returns:
            Dictionary with success status and error message if failed
        """
        try:
            # Validate email address
            if not to or "@" not in to:
                logger.error(f"Invalid email address: {to}")
                return {"success": False, "error": "Invalid email address"}
            
            # Check SMTP configuration
            if not self.smtp_user or not self.smtp_pass:
                logger.error("SMTP credentials not configured")
                return {"success": False, "error": "SMTP credentials not configured"}
            
            # Create email message
            msg = MIMEMultipart("alternative")
            msg["Subject"] = subject
            msg["From"] = from_email or self.smtp_user
            msg["To"] = to
            
            # Add HTML content
            html_part = MIMEText(html_content, "html")
            msg.attach(html_part)
            
            # Send email with retry logic
            max_retries = 3
            for attempt in range(max_retries):
                try:
                    with smtplib.SMTP(self.smtp_host, self.smtp_port, timeout=30) as server:
                        if self.use_tls:
                            server.starttls()
                        server.login(self.smtp_user, self.smtp_pass)
                        server.send_message(msg)
                    
                    logger.info(f"Email sent successfully to {to}")
                    return {"success": True}
                    
                except smtplib.SMTPAuthenticationError as e:
                    logger.error(f"SMTP authentication failed for {to}: {e}")
                    return {"success": False, "error": "SMTP authentication failed"}
                except smtplib.SMTPRecipientsRefused as e:
                    logger.error(f"Recipient refused for {to}: {e}")
                    return {"success": False, "error": "Recipient email address refused"}
                except smtplib.SMTPServerDisconnected as e:
                    logger.warning(f"SMTP server disconnected (attempt {attempt + 1}): {e}")
                    if attempt < max_retries - 1:
                        time.sleep(2 ** attempt)  # Exponential backoff
                        continue
                    else:
                        return {"success": False, "error": "SMTP server connection failed"}
                except Exception as e:
                    logger.error(f"SMTP error for {to} (attempt {attempt + 1}): {e}")
                    if attempt < max_retries - 1:
                        time.sleep(2 ** attempt)
                        continue
                    else:
                        return {"success": False, "error": str(e)}
            
        except Exception as e:
            logger.error(f"Unexpected email error for {to}: {e}")
            return {"success": False, "error": str(e)}
    
    def send_bulk_emails(
        self,
        recipients: List[Dict[str, Any]],
        subject: str,
        html_content_template: str,
        template_vars: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """
        Send bulk emails to multiple recipients
        
        Args:
            recipients: List of dicts with 'email' and optional template variables
            subject: Email subject
            html_content_template: HTML template (can use Jinja2 syntax)
            template_vars: Common template variables for all recipients
        
        Returns:
            Dictionary with sent count, failed count, and failed recipients
        """
        sent_count = 0
        failed_count = 0
        failed_recipients = []
        
        # Render template once if no per-recipient variables
        if template_vars:
            try:
                template = template_env.from_string(html_content_template)
                html_content = template.render(**template_vars)
            except Exception as e:
                logger.error(f"Template rendering error: {e}")
                html_content = html_content_template
        else:
            html_content = html_content_template
        
        for recipient in recipients:
            email = recipient.get('email')
            if not email:
                failed_count += 1
                failed_recipients.append({"email": email, "error": "No email address"})
                continue
            
            # Render template with recipient-specific variables if needed
            if not template_vars and recipient.get('vars'):
                try:
                    template = template_env.from_string(html_content_template)
                    html_content = template.render(**recipient.get('vars', {}))
                except Exception as e:
                    logger.warning(f"Template rendering error for {email}: {e}")
            
            result = self.send_email(email, subject, html_content)
            
            if result['success']:
                sent_count += 1
            else:
                failed_count += 1
                failed_recipients.append({
                    "email": email,
                    "error": result.get('error', 'Unknown error')
                })
        
        return {
            "success": True,
            "sent": sent_count,
            "failed": failed_count,
            "total": len(recipients),
            "failed_recipients": failed_recipients
        }
    
    def render_template(self, template_name: str, **kwargs) -> str:
        """
        Render Jinja2 template
        
        Args:
            template_name: Template file name
            **kwargs: Template variables
        
        Returns:
            Rendered HTML string
        """
        try:
            template = template_env.get_template(template_name)
            return template.render(**kwargs)
        except Exception as e:
            logger.error(f"Template rendering error for {template_name}: {e}")
            return f"Template error: {e}"













