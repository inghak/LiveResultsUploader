-- Migration: Simplify live_results to match results.json format 1:1
-- This eliminates conversion logic and uses the same code for historical and live results

-- Drop and recreate table with exact results.json structure
DROP TABLE IF EXISTS live_results CASCADE;

CREATE TABLE live_results (
  id TEXT PRIMARY KEY,  -- From results.json
  competition_date DATE NOT NULL,
  
  -- Exact fields from results.json
  "eCard" TEXT NOT NULL,
  "eCard2" TEXT DEFAULT '',
  "firstName" TEXT NOT NULL,
  "lastName" TEXT NOT NULL,
  time TEXT NOT NULL,  -- "27:52" format, not seconds
  status TEXT DEFAULT 'A',
  "statusMessage" TEXT DEFAULT '',
  class TEXT NOT NULL,
  course TEXT DEFAULT '',
  points TEXT DEFAULT '0',
  "teamId" TEXT DEFAULT '',
  "teamName" TEXT DEFAULT '',
  
  -- Split times as JSONB with exact results.json structure
  -- [{"number": 2, "code": "52", "splittime": 100, "totaltime": 100}, ...]
  "splitTimes" JSONB DEFAULT '[]'::jsonb,
  
  -- Runner linking (optional - no FK constraint to avoid dependency issues)
  runner_id UUID,
  
  -- Metadata
  finished_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Unique constraint: one result per eCard per competition
  UNIQUE(competition_date, "eCard")
);

-- Indexes for performance
CREATE INDEX idx_live_results_date ON live_results(competition_date);
CREATE INDEX idx_live_results_class ON live_results(competition_date, class);
CREATE INDEX idx_live_results_finished ON live_results(competition_date, finished_at DESC);

-- Enable Row Level Security
ALTER TABLE live_results ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Anyone can read
CREATE POLICY "Anyone can view live results"
  ON live_results FOR SELECT
  USING (true);

-- RLS Policy: Only service role can write (from C# app)
CREATE POLICY "Service role can insert live results"
  ON live_results FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role can update live results"
  ON live_results FOR UPDATE
  USING (auth.role() = 'service_role');

CREATE POLICY "Service role can delete live results"
  ON live_results FOR DELETE
  USING (auth.role() = 'service_role');

-- Add to Realtime publication
ALTER PUBLICATION supabase_realtime ADD TABLE live_results;

-- Helper function: Get all live results for a competition
CREATE OR REPLACE FUNCTION get_live_results(competition_date_param DATE)
RETURNS SETOF live_results AS $$
  SELECT * FROM live_results
  WHERE competition_date = competition_date_param
  ORDER BY finished_at DESC;
$$ LANGUAGE sql STABLE;

-- Helper function: Cleanup old live results (older than 7 days)
CREATE OR REPLACE FUNCTION cleanup_old_live_results()
RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM live_results
  WHERE competition_date < CURRENT_DATE - INTERVAL '7 days';
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;
