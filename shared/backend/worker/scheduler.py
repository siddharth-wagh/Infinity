"""
APScheduler entrypoint for background jobs
Runs scheduled tasks independently from the API server
"""

import logging
import sys
from pathlib import Path

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent.parent))

from apscheduler.schedulers.blocking import BlockingScheduler
from apscheduler.triggers.cron import CronTrigger
import pytz

from app.core.config import settings
from app.core.utils.logger import setup_logging
from app.core.supabase_client import init_supabase
from app.core.ai.openai_client import init_openai

# Import job functions
from worker.jobs.daily_birthdays import send_birthday_messages_job
from worker.jobs.weekly_newsletter import send_weekly_newsletter_job
from worker.jobs.daily_goal_digest import send_daily_goal_digest_job

# Set up logging
setup_logging()
logger = logging.getLogger(__name__)


def schedule_jobs(scheduler: BlockingScheduler):
    """Schedule all background jobs"""
    timezone = pytz.timezone(settings.TIMEZONE)
    
    try:
        # Daily birthday messages at configured time (default: 09:00 IST)
        scheduler.add_job(
            send_birthday_messages_job,
            CronTrigger(
                hour=settings.BIRTHDAY_MESSAGE_HOUR,
                minute=settings.BIRTHDAY_MESSAGE_MINUTE,
                timezone=timezone
            ),
            id="birthday_messages",
            name="Send Birthday Messages",
            replace_existing=True
        )
        logger.info(f"Scheduled birthday messages job for {settings.BIRTHDAY_MESSAGE_HOUR}:{settings.BIRTHDAY_MESSAGE_MINUTE:02d} {settings.TIMEZONE}")
        
        # Weekly newsletter on Sunday at configured time (default: 09:00 IST)
        scheduler.add_job(
            send_weekly_newsletter_job,
            CronTrigger(
                day_of_week=settings.NEWSLETTER_DAY,
                hour=settings.NEWSLETTER_HOUR,
                minute=settings.NEWSLETTER_MINUTE,
                timezone=timezone
            ),
            id="weekly_newsletter",
            name="Send Weekly Newsletter",
            replace_existing=True
        )
        logger.info(f"Scheduled weekly newsletter job for {settings.NEWSLETTER_DAY} at {settings.NEWSLETTER_HOUR}:{settings.NEWSLETTER_MINUTE:02d} {settings.TIMEZONE}")
        
        # Daily goal digest at configured time (default: 09:00 IST)
        scheduler.add_job(
            send_daily_goal_digest_job,
            CronTrigger(
                hour=settings.GOAL_DIGEST_HOUR,
                minute=settings.GOAL_DIGEST_MINUTE,
                timezone=timezone
            ),
            id="daily_goal_digest",
            name="Send Daily Goal Digest",
            replace_existing=True
        )
        logger.info(f"Scheduled daily goal digest job for {settings.GOAL_DIGEST_HOUR}:{settings.GOAL_DIGEST_MINUTE:02d} {settings.TIMEZONE}")
        
        logger.info("✅ All jobs scheduled successfully")
        
    except Exception as e:
        logger.error(f"Error scheduling jobs: {e}")
        raise


def main():
    """Main entrypoint for worker process"""
    logger.info("🚀 Starting Advisor 360 Worker...")
    logger.info(f"Environment: {settings.ENVIRONMENT}")
    logger.info(f"Timezone: {settings.TIMEZONE}")
    
    # Initialize services
    logger.info("Initializing services...")
    init_supabase()
    init_openai()
    
    # Create scheduler
    scheduler = BlockingScheduler(timezone=settings.TIMEZONE)
    
    # Schedule jobs
    schedule_jobs(scheduler)
    
    # Start scheduler (this will block)
    logger.info("⏰ Starting scheduler...")
    try:
        scheduler.start()
    except (KeyboardInterrupt, SystemExit):
        logger.info("👋 Shutting down worker...")
        scheduler.shutdown()


if __name__ == "__main__":
    main()













