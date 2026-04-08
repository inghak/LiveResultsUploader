-- Migration: Live Results System for Real-time Competition Updates
-- Allows målgang PC to upload results in real-time during competitions
-- Real-time updates via Supabase Realtime (WebSocket)

-- 1. Create live_results table
CREATE TABLE IF NOT EXISTS live_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  competition_date DATE NOT NULL,
  
  -- Runner info
  runner_id TEXT,  -- Link to runners.runner_id if match exists
  ecard TEXT NOT NULL,
  ecard2 TEXT,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  
  -- Result data
  class TEXT NOT NULL,
  course TEXT,
  time_seconds INTEGER,  -- Time in seconds (null if DNF/DNS)
  status TEXT NOT NULL,  -- 'OK', 'DNF', 'DNS', 'MP', 'DSQ'
  status_message TEXT,
  points INTEGER DEFAULT 0,
  
  -- Team
  team_id TEXT,
  team_name TEXT,
  
  -- Split times (JSONB for flexibility)
  split_times JSONB,  -- Array of { control, time, controlCode }
  
  -- Metadata
  finished_at TIMESTAMPTZ DEFAULT NOW(),  -- When result came in
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Prevent duplicates (same runner, same competition)
  UNIQUE(competition_date, ecard, class)
);

-- 2. Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_live_results_date ON live_results(competition_date);
CREATE INDEX IF NOT EXISTS idx_live_results_class ON live_results(competition_date, class);
CREATE INDEX IF NOT EXISTS idx_live_results_finished ON live_results(finished_at DESC);
CREATE INDEX IF NOT EXISTS idx_live_results_ecard ON live_results(ecard);
CREATE INDEX IF NOT EXISTS idx_live_results_runner ON live_results(runner_id) WHERE runner_id IS NOT NULL;

-- 3. Enable Row Level Security
ALTER TABLE live_results ENABLE ROW LEVEL SECURITY;

-- 4. RLS Policy: Anyone can read live results
CREATE POLICY "Anyone can view live results"
  ON live_results FOR SELECT
  USING (true);

-- 5. RLS Policy: Only service role can insert/update (from C# app)
CREATE POLICY "Service role can insert live results"
  ON live_results FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role can update live results"
  ON live_results FOR UPDATE
  USING (auth.role() = 'service_role');

CREATE POLICY "Service role can delete live results"
  ON live_results FOR DELETE
  USING (auth.role() = 'service_role');

-- 6. Enable Realtime for this table
-- This command adds the table to the supabase_realtime publication
-- Verify in Supabase Dashboard → Database → Publications → supabase_realtime
ALTER PUBLICATION supabase_realtime ADD TABLE live_results;

-- 7. Trigger to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_live_results_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_live_results_updated_at
  BEFORE UPDATE ON live_results
  FOR EACH ROW
  EXECUTE FUNCTION update_live_results_updated_at();

-- 8. Cleanup function (called after competition or daily)
CREATE OR REPLACE FUNCTION cleanup_old_live_results(days_old INTEGER DEFAULT 1)
RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM live_results
  WHERE competition_date < CURRENT_DATE - days_old;
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 9. Helper function to get latest results for a competition
CREATE OR REPLACE FUNCTION get_latest_live_results(
  comp_date DATE,
  limit_count INTEGER DEFAULT 10
)
RETURNS TABLE (
  id UUID,
  ecard TEXT,
  first_name TEXT,
  last_name TEXT,
  class TEXT,
  time_seconds INTEGER,
  status TEXT,
  team_name TEXT,
  finished_at TIMESTAMPTZ
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    lr.id,
    lr.ecard,
    lr.first_name,
    lr.last_name,
    lr.class,
    lr.time_seconds,
    lr.status,
    lr.team_name,
    lr.finished_at
  FROM live_results lr
  WHERE lr.competition_date = comp_date
  ORDER BY lr.finished_at DESC
  LIMIT limit_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 10. Comment on table for documentation
COMMENT ON TABLE live_results IS 'Live competition results uploaded in real-time from målgang PC during races. Automatically cleaned up after competition ends.';
COMMENT ON COLUMN live_results.split_times IS 'JSONB array of split times: [{ control: 1, time: 123, controlCode: "31" }, ...]';
COMMENT ON COLUMN live_results.finished_at IS 'Timestamp when runner finished (result uploaded), used for "latest results" banner';
