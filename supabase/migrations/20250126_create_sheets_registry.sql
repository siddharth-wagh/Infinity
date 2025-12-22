-- Create sheets_registry table for multi-tenant Google Sheets sync
CREATE TABLE IF NOT EXISTS public.sheets_registry (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mfd_id UUID NOT NULL REFERENCES mfds(id) ON DELETE CASCADE,
  sheet_id TEXT NOT NULL,
  secret_token TEXT NOT NULL UNIQUE,
  last_synced_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  is_active BOOLEAN DEFAULT true,
  UNIQUE(mfd_id, sheet_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_sheets_registry_mfd_id ON public.sheets_registry(mfd_id);
CREATE INDEX IF NOT EXISTS idx_sheets_registry_sheet_id ON public.sheets_registry(sheet_id);
CREATE INDEX IF NOT EXISTS idx_sheets_registry_secret_token ON public.sheets_registry(secret_token);

-- Trigger to keep updated_at fresh
CREATE OR REPLACE FUNCTION public.set_sheets_registry_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sheets_registry_updated ON public.sheets_registry;
CREATE TRIGGER trg_sheets_registry_updated
BEFORE UPDATE ON public.sheets_registry
FOR EACH ROW EXECUTE FUNCTION public.set_sheets_registry_updated_at();

-- Enable RLS
ALTER TABLE public.sheets_registry ENABLE ROW LEVEL SECURITY;

-- RLS Policy: MFDs can only see their own sheet registrations
CREATE POLICY "MFDs can view own sheet registrations" ON public.sheets_registry
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM mfds 
      WHERE mfds.id = sheets_registry.mfd_id 
      AND mfds.user_id = auth.uid()
    )
  );

CREATE POLICY "MFDs can insert own sheet registrations" ON public.sheets_registry
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM mfds 
      WHERE mfds.id = sheets_registry.mfd_id 
      AND mfds.user_id = auth.uid()
    )
  );

CREATE POLICY "MFDs can update own sheet registrations" ON public.sheets_registry
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM mfds 
      WHERE mfds.id = sheets_registry.mfd_id 
      AND mfds.user_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM mfds 
      WHERE mfds.id = sheets_registry.mfd_id 
      AND mfds.user_id = auth.uid()
    )
  );

CREATE POLICY "MFDs can delete own sheet registrations" ON public.sheets_registry
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM mfds 
      WHERE mfds.id = sheets_registry.mfd_id 
      AND mfds.user_id = auth.uid()
    )
  );

-- Function to generate secret token
CREATE OR REPLACE FUNCTION public.generate_secret_token()
RETURNS TEXT AS $$
BEGIN
  RETURN encode(gen_random_bytes(32), 'hex');
END;
$$ LANGUAGE plpgsql;














