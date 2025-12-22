-- Add new fields to meetings table for enhanced MOM functionality
-- These fields support voice recording, AI summarization, and better meeting tracking

-- Add title field
ALTER TABLE public.meetings 
ADD COLUMN IF NOT EXISTS title TEXT;

-- Add raw_transcript field (full transcript from voice recording)
ALTER TABLE public.meetings 
ADD COLUMN IF NOT EXISTS raw_transcript TEXT;

-- Add recording_duration field (duration in seconds)
ALTER TABLE public.meetings 
ADD COLUMN IF NOT EXISTS recording_duration INTEGER;

-- Add audio_file_path field (path to audio file)
ALTER TABLE public.meetings 
ADD COLUMN IF NOT EXISTS audio_file_path TEXT;

-- Add updated_at field
ALTER TABLE public.meetings 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Create index on updated_at for better query performance
CREATE INDEX IF NOT EXISTS idx_meetings_updated_at ON public.meetings(updated_at);

-- Update existing records to set updated_at = created_at
UPDATE public.meetings
SET updated_at = created_at
WHERE updated_at IS NULL;

-- Add comment to columns for documentation
COMMENT ON COLUMN public.meetings.title IS 'Meeting title or subject';
COMMENT ON COLUMN public.meetings.raw_transcript IS 'Full raw transcript from voice recording before AI processing';
COMMENT ON COLUMN public.meetings.recording_duration IS 'Duration of voice recording in seconds';
COMMENT ON COLUMN public.meetings.audio_file_path IS 'Path to stored audio file (if audio recording is saved)';
COMMENT ON COLUMN public.meetings.updated_at IS 'Last update timestamp';







