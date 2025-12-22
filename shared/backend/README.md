# Advisor 360 Backend

Production-ready cloud backend for the Advisor 360 financial advisory platform.

## Architecture

The backend is split into two main components:

1. **API Service** (`app/`) - FastAPI application handling HTTP requests
2. **Worker Service** (`worker/`) - Background scheduler for automated jobs

## Features

### AI/ML Capabilities
- **Shardul AI Agent** - Natural language processing for client queries and task creation
- **Meeting Summarization** - AI-powered meeting transcript analysis
- **Audio Transcription** - Whisper-based audio-to-text conversion
- **Minutes of Meeting Extraction** - Automatic extraction of Touchpoints and EBUs from meeting text

### Communication
- **WhatsApp Messaging** - Send messages via Facebook Graph API
- **Email Operations** - Daily summaries, newsletters, and bulk emails
- **Text-to-Speech** - Multi-language TTS (English, Hindi, Marathi, Gujarati)

### Automation
- **Daily Birthday Messages** - Automated WhatsApp birthday greetings
- **Weekly Newsletter** - Automated weekly financial insights emails
- **Daily Goal Digest** - Task and deadline reminders

## Quick Start

### Local Development (Without Docker)

1. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

2. **Configure Environment**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

3. **Run API Server**
   ```bash
   uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```

4. **Run Worker** (in separate terminal)
   ```bash
   python -m worker.scheduler
   ```

### Docker Deployment

1. **Build and Run**
   ```bash
   cd deploy
   docker-compose up --build
   ```

   This starts:
   - API service on port 8000
   - Worker service (background jobs)
   - Nginx reverse proxy on port 80

2. **Production Deployment**
   - Configure SSL certificates in `deploy/ssl/`
   - Update `nginx.conf` to enable HTTPS
   - Set `ENVIRONMENT=production` in `.env`

## API Endpoints

### Health & Status
- `GET /` - Root endpoint with service info
- `GET /health` - Health check

### AI Agent
- `POST /agent` - Shardul AI agent endpoint
- `POST /agent/detect-intent` - Intent detection
- `POST /agent/parse-filters` - Query filter parsing

### Meetings
- `POST /meetings/summarize` - Summarize meeting transcript
- `POST /meetings/summarize-audio` - Summarize from audio file
- `GET /meetings/recent` - Get recent meeting summaries

### Audio
- `POST /audio/transcribe` - Transcribe audio file
- `GET /audio/supported-formats` - List supported formats

### Minutes of Meeting
- `POST /mom/extract` - Extract Touchpoints and EBUs from MoM text

### WhatsApp
- `POST /whatsapp/send` - Send WhatsApp message
- `POST /whatsapp/send-bulk` - Send bulk WhatsApp messages

### Email Operations
- `POST /email/daily-summary` - Send daily summary email
- `POST /email/bulk-daily-summary` - Send bulk daily summaries

### Newsletters
- `POST /newsletters/send` - Send weekly newsletter

### Text-to-Speech
- `POST /tts/generate` - Generate speech from text
- `GET /tts/supported-languages` - List supported languages

## Flutter Integration

The Flutter app should call endpoints using:

```
https://<API_DOMAIN>/agent
https://<API_DOMAIN>/meetings/summarize
https://<API_DOMAIN>/mom/extract
https://<API_DOMAIN>/whatsapp/send
https://<API_DOMAIN>/email/daily-summary
```

### Authentication

All endpoints (except `/health` and `/`) require authentication via Supabase JWT token:

```
Authorization: Bearer <supabase-jwt-token>
```

The token is verified and user information is extracted for data filtering.

## Environment Variables

See `.env.example` for all required environment variables.

### Required
- `SUPABASE_URL` - Your Supabase project URL
- `SUPABASE_SERVICE_ROLE_KEY` - Supabase service role key (bypasses RLS)
- `OPENAI_API_KEY` - OpenAI API key for GPT and Whisper

### Optional
- `WA_PHONE_NUMBER_ID` - WhatsApp phone number ID
- `WA_ACCESS_TOKEN` - WhatsApp access token
- `SMTP_USER` / `SMTP_PASS` - Email credentials

## Scheduled Jobs

The worker service runs these automated jobs:

1. **Daily Birthday Messages** - 09:00 IST daily
2. **Weekly Newsletter** - Sunday 09:00 IST
3. **Daily Goal Digest** - 09:00 IST daily

Configure timing in `.env`:
```
BIRTHDAY_MESSAGE_HOUR=9
BIRTHDAY_MESSAGE_MINUTE=0
NEWSLETTER_DAY=sun
NEWSLETTER_HOUR=9
GOAL_DIGEST_HOUR=9
```

## Project Structure

```
backend/
├── app/
│   ├── main.py              # FastAPI entrypoint
│   ├── routes/              # API route handlers
│   ├── core/                # Core business logic
│   │   ├── ai/              # AI/ML modules
│   │   ├── communications/  # WhatsApp/Email services
│   │   ├── database/        # Database operations
│   │   └── utils/           # Utilities
│   ├── schemas/             # Pydantic models
│   └── middleware/          # Auth & logging middleware
├── worker/
│   ├── scheduler.py         # APScheduler entrypoint
│   └── jobs/                # Scheduled job functions
├── deploy/
│   ├── Dockerfile.api       # API container
│   ├── Dockerfile.worker   # Worker container
│   ├── docker-compose.yml  # Docker Compose config
│   └── nginx.conf          # Nginx configuration
├── requirements.txt         # Python dependencies
└── README.md              # This file
```

## Development

### Running Tests
```bash
pytest tests/
```

### Code Formatting
```bash
black app/ worker/
isort app/ worker/
```

### Type Checking
```bash
mypy app/ worker/
```

## Production Deployment

1. **Set Environment Variables**
   - Use secure secret management (AWS Secrets Manager, etc.)
   - Never commit `.env` files

2. **Configure SSL**
   - Place certificates in `deploy/ssl/`
   - Update `nginx.conf` for HTTPS

3. **Database Setup**
   - Ensure Supabase RLS policies are configured
   - Use service role key for backend operations

4. **Monitoring**
   - Set up health check monitoring for `/health`
   - Configure logging aggregation
   - Set up error tracking (Sentry, etc.)

## Support

For issues or questions, please contact the development team.













