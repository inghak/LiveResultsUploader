-- Migration: Live Competitions Metadata Table
-- Stores competition metadata uploaded from målgang PC during live events
-- Companion to live_results table for complete real-time competition data

-- 1. Create live_competitions table
CREATE TABLE IF NOT EXISTS live_competitions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  competition_date DATE NOT NULL UNIQUE,
  
  -- Exact match with metadata.json structure
  name TEXT NOT NULL,
  date TEXT NOT NULL,  -- ISO date string (same as competition_date but as TEXT)
  organizer TEXT NOT NULL,
  location TEXT NOT NULL,
  
  -- Courses info (JSONB array - exact match with metadata.json)
  -- [{ name: "A", length: 2300, level: "1", controls: [{no: 1, code: "57"}, ...] }, ...]
  courses JSONB NOT NULL DEFAULT '[]'::jsonb,
  
  -- Additional metadata from metadata.json
  "eventType" TEXT DEFAULT 'Normal',
  "terrainType" TEXT DEFAULT 'Skog',
  
  -- Competition status (for lifecycle management)
  status TEXT DEFAULT 'live' CHECK (status IN ('upcoming', 'live', 'completed', 'cancelled')),
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 1b. Add missing columns if table already exists (migration support)
DO $$ 
BEGIN
  -- Add eventType if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'eventType'
  ) THEN
    ALTER TABLE live_competitions ADD COLUMN "eventType" TEXT DEFAULT 'Normal';
  END IF;
  
  -- Add terrainType if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'terrainType'
  ) THEN
    ALTER TABLE live_competitions ADD COLUMN "terrainType" TEXT DEFAULT 'Skog';
  END IF;
  
  -- Add date column if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'date'
  ) THEN
    ALTER TABLE live_competitions ADD COLUMN date TEXT;
    -- Populate from competition_date
    UPDATE live_competitions SET date = competition_date::TEXT WHERE date IS NULL;
    ALTER TABLE live_competitions ALTER COLUMN date SET NOT NULL;
  END IF;
  
  -- Remove old incorrect columns if they exist
  IF EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'time_of_day'
  ) THEN
    ALTER TABLE live_competitions DROP COLUMN time_of_day;
  END IF;
  
  IF EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'description'
  ) THEN
    ALTER TABLE live_competitions DROP COLUMN description;
  END IF;
  
  IF EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'live_competitions' AND column_name = 'event_url'
  ) THEN
    ALTER TABLE live_competitions DROP COLUMN event_url;
  END IF;
END $$;

-- 2. Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_live_competitions_date ON live_competitions(competition_date);
CREATE INDEX IF NOT EXISTS idx_live_competitions_status ON live_competitions(status);
CREATE INDEX IF NOT EXISTS idx_live_competitions_date_status ON live_competitions(competition_date, status);

-- 3. Enable Row Level Security
ALTER TABLE live_competitions ENABLE ROW LEVEL SECURITY;

-- 4. RLS Policy: Anyone can read live competitions
DROP POLICY IF EXISTS "Anyone can view live competitions" ON live_competitions;
CREATE POLICY "Anyone can view live competitions"
  ON live_competitions FOR SELECT
  USING (true);

-- 5. RLS Policy: Only service role can insert/update/delete (from C# app)
DROP POLICY IF EXISTS "Service role can insert live competitions" ON live_competitions;
CREATE POLICY "Service role can insert live competitions"
  ON live_competitions FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

DROP POLICY IF EXISTS "Service role can update live competitions" ON live_competitions;
CREATE POLICY "Service role can update live competitions"
  ON live_competitions FOR UPDATE
  USING (auth.role() = 'service_role');

DROP POLICY IF EXISTS "Service role can delete live competitions" ON live_competitions;
CREATE POLICY "Service role can delete live competitions"
  ON live_competitions FOR DELETE
  USING (auth.role() = 'service_role');

-- 6. Enable Realtime for this table (idempotent - safe to run multiple times)
-- This allows frontend to receive live updates when metadata changes
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' 
    AND tablename = 'live_competitions'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE live_competitions;
  END IF;
END $$;

-- 7. Trigger to auto-update updated_at timestamp
DROP TRIGGER IF EXISTS set_live_competitions_updated_at ON live_competitions;
CREATE TRIGGER set_live_competitions_updated_at
  BEFORE UPDATE ON live_competitions
  FOR EACH ROW
  EXECUTE FUNCTION update_live_results_updated_at();  -- Reuse trigger function from 007

-- 8. Helper function to get active live competition
DROP FUNCTION IF EXISTS get_live_competition(DATE);
CREATE OR REPLACE FUNCTION get_live_competition(comp_date DATE)
RETURNS TABLE (
  id UUID,
  competition_date DATE,
  name TEXT,
  date TEXT,
  organizer TEXT,
  location TEXT,
  courses JSONB,
  "eventType" TEXT,
  "terrainType" TEXT,
  status TEXT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    lc.id,
    lc.competition_date,
    lc.name,
    lc.date,
    lc.organizer,
    lc.location,
    lc.courses,
    lc."eventType",
    lc."terrainType",
    lc.status
  FROM live_competitions lc
  WHERE lc.competition_date = comp_date
  LIMIT 1;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 9. Function to mark competition as completed (call after event ends)
CREATE OR REPLACE FUNCTION complete_live_competition(comp_date DATE)
RETURNS BOOLEAN AS $$
BEGIN
  UPDATE live_competitions
  SET status = 'completed'
  WHERE competition_date = comp_date
    AND status = 'live';
  
  RETURN FOUND;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 10. Cleanup function (removes old live competitions)
CREATE OR REPLACE FUNCTION cleanup_old_live_competitions(days_old INTEGER DEFAULT 7)
RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM live_competitions
  WHERE competition_date < CURRENT_DATE - days_old
    AND status IN ('completed', 'cancelled');
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11. Comments for documentation
COMMENT ON TABLE live_competitions IS 'Competition metadata for live events. Exact 1:1 match with metadata.json format. One row per competition date. Auto-cleanup after 7 days.';
COMMENT ON COLUMN live_competitions.courses IS 'JSONB array matching metadata.json: [{ name: "A", length: 2300, level: "1", controls: [{no: 1, code: "57"}] }]';
COMMENT ON COLUMN live_competitions.status IS 'Competition status: upcoming (before), live (during), completed (after), cancelled';
COMMENT ON COLUMN live_competitions."eventType" IS 'Event type from metadata.json: Normal, Natt, Kveld, etc.';
COMMENT ON COLUMN live_competitions."terrainType" IS 'Terrain type from metadata.json: Skog, Park, By, etc.';
