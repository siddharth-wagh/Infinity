#!/usr/bin/env python3
"""
Setup verification script for Advisor 360 Backend
Checks that all required files and configurations are in place
"""

import os
import sys
from pathlib import Path

def check_file_exists(filepath: str, description: str) -> bool:
    """Check if a file exists"""
    exists = Path(filepath).exists()
    status = "✅" if exists else "❌"
    print(f"{status} {description}: {filepath}")
    return exists

def check_directory_exists(dirpath: str, description: str) -> bool:
    """Check if a directory exists"""
    exists = Path(dirpath).is_dir()
    status = "✅" if exists else "❌"
    print(f"{status} {description}: {dirpath}")
    return exists

def main():
    print("🔍 Verifying Advisor 360 Backend Setup...\n")
    
    all_good = True
    
    # Core structure
    print("📁 Core Structure:")
    all_good &= check_directory_exists("app", "Main application directory")
    all_good &= check_directory_exists("app/routes", "Routes directory")
    all_good &= check_directory_exists("app/core", "Core modules directory")
    all_good &= check_directory_exists("app/core/ai", "AI modules directory")
    all_good &= check_directory_exists("app/core/communications", "Communications directory")
    all_good &= check_directory_exists("app/core/database", "Database modules directory")
    all_good &= check_directory_exists("worker", "Worker directory")
    all_good &= check_directory_exists("worker/jobs", "Worker jobs directory")
    all_good &= check_directory_exists("deploy", "Deployment directory")
    
    print("\n📄 Key Files:")
    all_good &= check_file_exists("app/main.py", "Main FastAPI application")
    all_good &= check_file_exists("app/core/config.py", "Configuration module")
    all_good &= check_file_exists("app/core/supabase_client.py", "Supabase client")
    all_good &= check_file_exists("app/core/ai/shardul_agent.py", "Shardul AI agent")
    all_good &= check_file_exists("worker/scheduler.py", "Worker scheduler")
    all_good &= check_file_exists("requirements.txt", "Python dependencies")
    all_good &= check_file_exists("README.md", "Documentation")
    
    print("\n🎨 Templates:")
    all_good &= check_file_exists("app/core/communications/templates/birthday.txt", "Birthday template")
    all_good &= check_file_exists("app/core/communications/templates/newsletter.html", "Newsletter template")
    all_good &= check_file_exists("app/core/communications/templates/daily_summary.html", "Daily summary template")
    
    print("\n🐳 Docker:")
    all_good &= check_file_exists("deploy/Dockerfile.api", "API Dockerfile")
    all_good &= check_file_exists("deploy/Dockerfile.worker", "Worker Dockerfile")
    all_good &= check_file_exists("deploy/docker-compose.yml", "Docker Compose config")
    all_good &= check_file_exists("deploy/nginx.conf", "Nginx configuration")
    
    print("\n📋 Routes:")
    routes = [
        "app/routes/health.py",
        "app/routes/agent.py",
        "app/routes/meetings.py",
        "app/routes/audio.py",
        "app/routes/mom.py",
        "app/routes/whatsapp.py",
        "app/routes/email_ops.py",
        "app/routes/newsletters.py",
        "app/routes/tts.py",
    ]
    for route in routes:
        all_good &= check_file_exists(route, f"Route: {Path(route).stem}")
    
    print("\n" + "="*50)
    if all_good:
        print("✅ All checks passed! Backend is ready.")
        print("\nNext steps:")
        print("1. Copy .env.example to .env and configure")
        print("2. Install dependencies: pip install -r requirements.txt")
        print("3. Run API: uvicorn app.main:app --reload")
        print("4. Run Worker: python -m worker.scheduler")
        return 0
    else:
        print("❌ Some checks failed. Please review the errors above.")
        return 1

if __name__ == "__main__":
    sys.exit(main())













