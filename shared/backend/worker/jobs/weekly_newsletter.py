"""
Weekly newsletter job
Sends weekly newsletter emails to all opted-in contacts
"""

import logging
from datetime import datetime

from app.core.supabase_client import get_supabase, SupabaseService
from app.core.communications.email_service import EmailService

logger = logging.getLogger(__name__)


def send_weekly_newsletter_job():
    """Background job to send weekly newsletter"""
    logger.info("📧 Running scheduled weekly newsletter job")
    
    try:
        # Initialize services
        supabase_service = SupabaseService(use_admin=True)
        email_service = EmailService()
        
        # Query clients who opted in for emails
        try:
            # Note: Adjust query based on your Supabase schema
            # This assumes clients table has 'opt_in_email' and 'email' fields
            clients = supabase_service.client.from_('clients').select('*').execute()
            
            # Filter clients with email opt-in
            newsletter_recipients = []
            for client in clients.data or []:
                if client.get('opt_in_email') and client.get('email'):
                    newsletter_recipients.append(client)
            
            logger.info(f"Found {len(newsletter_recipients)} newsletter recipients")
            
            # Default newsletter content
            default_content = {
                "markets": "Markets have shown resilience this week with positive momentum in key sectors.",
                "insight": "Diversification remains crucial in current market conditions.",
                "action": "Review your portfolio allocation and consider rebalancing if needed.",
                "advisor_name": "Advisor 360",
                "date": datetime.now().strftime("%B %d, %Y")
            }
            
            # Send newsletter emails
            sent_count = 0
            failed_count = 0
            
            for client in newsletter_recipients:
                try:
                    client_name = client.get('name', 'Client')
                    email = client.get('email')
                    
                    # Render newsletter template
                    try:
                        html_content = email_service.render_template(
                            "newsletter.html",
                            contact=client,
                            **default_content
                        )
                    except Exception as e:
                        logger.warning(f"Template rendering failed, using fallback: {e}")
                        # Fallback HTML
                        html_content = f"""
                        <html>
                        <body>
                            <h1>Weekly Financial Insights</h1>
                            <h2>Market Update</h2>
                            <p>{default_content['markets']}</p>
                            <h2>Insight</h2>
                            <p>{default_content['insight']}</p>
                            <h2>Action Items</h2>
                            <p>{default_content['action']}</p>
                            <p>Best regards,<br>{default_content['advisor_name']}</p>
                        </body>
                        </html>
                        """
                    
                    # Send email
                    result = email_service.send_email(
                        email,
                        "📊 Weekly Financial Insights",
                        html_content
                    )
                    
                    if result['success']:
                        sent_count += 1
                        logger.info(f"✅ Newsletter sent to {client_name} ({email})")
                    else:
                        failed_count += 1
                        logger.error(f"❌ Failed to send newsletter to {client_name}: {result.get('error')}")
                        
                except Exception as e:
                    failed_count += 1
                    logger.error(f"Error sending newsletter to {client.get('name')}: {e}")
            
            logger.info(f"Weekly newsletter job completed: {sent_count} sent, {failed_count} failed")
            
        except Exception as e:
            logger.error(f"Error querying clients for newsletter: {e}")
            
    except Exception as e:
        logger.error(f"Error in weekly newsletter job: {e}")
        import traceback
        logger.error(traceback.format_exc())













