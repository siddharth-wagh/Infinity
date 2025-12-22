"""
Daily goal digest job
Sends daily summary of goal deadlines and tasks
"""

import logging
from datetime import datetime, date, timedelta

from app.core.supabase_client import get_supabase, SupabaseService
from app.core.communications.email_service import EmailService

logger = logging.getLogger(__name__)


def send_daily_goal_digest_job():
    """Background job to send daily goal deadline digest"""
    logger.info("📋 Running scheduled daily goal digest job")
    
    try:
        # Initialize services
        supabase_service = SupabaseService(use_admin=True)
        email_service = EmailService()
        
        # Query tasks/goals due today or soon
        try:
            today = date.today()
            
            # Query tasks due today
            tasks_due_today = supabase_service.client.from_('tasks_new').select('*').eq(
                'due_date', today.isoformat()
            ).execute()
            
            # Query tasks due in next 3 days
            three_days_later = (today + timedelta(days=3)).isoformat()
            tasks_due_soon = supabase_service.client.from_('tasks_new').select('*').gte(
                'due_date', today.isoformat()
            ).lte('due_date', three_days_later).execute()
            
            tasks_today = tasks_due_today.data or []
            tasks_soon = tasks_due_soon.data or []
            
            logger.info(f"Found {len(tasks_today)} tasks due today, {len(tasks_soon)} tasks due soon")
            
            # Group tasks by MFD user
            tasks_by_mfd = {}
            for task in tasks_today + tasks_soon:
                mfd_id = task.get('assigned_mfd_user_id')
                if mfd_id:
                    if mfd_id not in tasks_by_mfd:
                        tasks_by_mfd[mfd_id] = []
                    tasks_by_mfd[mfd_id].append(task)
            
            # Send digest emails to MFDs
            sent_count = 0
            failed_count = 0
            
            for mfd_id, tasks in tasks_by_mfd.items():
                try:
                    # Get MFD user details
                    mfd_user = supabase_service.client.from_('mfd_users').select('*').eq('id', mfd_id).execute()
                    
                    if not mfd_user.data:
                        logger.warning(f"MFD user {mfd_id} not found")
                        continue
                    
                    mfd_email = mfd_user.data[0].get('email')
                    mfd_name = mfd_user.data[0].get('name', 'MFD')
                    
                    if not mfd_email:
                        logger.warning(f"No email for MFD {mfd_id}")
                        continue
                    
                    # Generate digest HTML
                    tasks_html = ""
                    for task in tasks[:10]:  # Limit to 10 tasks
                        task_title = task.get('title') or task.get('task_description', 'Task')
                        due_date = task.get('due_date', '')
                        tasks_html += f"<li><strong>{task_title}</strong> - Due: {due_date}</li>"
                    
                    html_content = f"""
                    <html>
                    <body>
                        <h1>📋 Daily Goal Digest</h1>
                        <p>Hello {mfd_name},</p>
                        <p>Here are your tasks and goals:</p>
                        <ul>{tasks_html}</ul>
                        <p>Have a productive day!</p>
                    </body>
                    </html>
                    """
                    
                    # Send email
                    result = email_service.send_email(
                        mfd_email,
                        f"📋 Daily Goal Digest - {today.strftime('%d/%m/%Y')}",
                        html_content
                    )
                    
                    if result['success']:
                        sent_count += 1
                        logger.info(f"✅ Goal digest sent to {mfd_name} ({mfd_email})")
                    else:
                        failed_count += 1
                        logger.error(f"❌ Failed to send goal digest to {mfd_name}: {result.get('error')}")
                        
                except Exception as e:
                    failed_count += 1
                    logger.error(f"Error sending goal digest to MFD {mfd_id}: {e}")
            
            logger.info(f"Daily goal digest job completed: {sent_count} sent, {failed_count} failed")
            
        except Exception as e:
            logger.error(f"Error querying tasks for goal digest: {e}")
            
    except Exception as e:
        logger.error(f"Error in daily goal digest job: {e}")
        import traceback
        logger.error(traceback.format_exc())













