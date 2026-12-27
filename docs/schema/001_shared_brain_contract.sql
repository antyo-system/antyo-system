-- ============================================================
-- ANTYO Shared Brain Contract
-- Additive migration. Apply AFTER antyo-mobile
-- supabase/migrations/001_initial_schema.sql
--
-- Requires: users(id TEXT), requesting_user_id(),
--           update_updated_at_column()
-- Compatible with Clerk TEXT user ids.
-- ============================================================

-- ------------------------------------------------------------
-- 0. Helpers (idempotent; safe if Focus schema already created them)
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION requesting_user_id()
RETURNS TEXT AS $$
  SELECT NULLIF(
    current_setting('request.jwt.claims', true)::json->>'sub',
    ''
  )::TEXT;
$$ LANGUAGE SQL STABLE;

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------
-- 1. domain_privacy_settings — Sabbath + per-domain controls
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS domain_privacy_settings (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,

  sabbath_mode_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  sabbath_started_at   TIMESTAMPTZ,
  sabbath_ends_at      TIMESTAMPTZ,

  focus_ingest_enabled         BOOLEAN NOT NULL DEFAULT TRUE,
  focus_ai_read_enabled        BOOLEAN NOT NULL DEFAULT TRUE,
  focus_gamification_enabled   BOOLEAN NOT NULL DEFAULT TRUE,

  health_ingest_enabled        BOOLEAN NOT NULL DEFAULT TRUE,
  health_ai_read_enabled       BOOLEAN NOT NULL DEFAULT TRUE,
  health_gamification_enabled  BOOLEAN NOT NULL DEFAULT TRUE,

  finance_ingest_enabled       BOOLEAN NOT NULL DEFAULT TRUE,
  finance_ai_read_enabled      BOOLEAN NOT NULL DEFAULT TRUE,
  finance_gamification_enabled BOOLEAN NOT NULL DEFAULT TRUE,

  relationship_ingest_enabled        BOOLEAN NOT NULL DEFAULT TRUE,
  relationship_ai_read_enabled       BOOLEAN NOT NULL DEFAULT FALSE,
  relationship_gamification_enabled  BOOLEAN NOT NULL DEFAULT TRUE,

  story_ingest_enabled         BOOLEAN NOT NULL DEFAULT TRUE,
  story_ai_read_enabled        BOOLEAN NOT NULL DEFAULT FALSE,
  story_gamification_enabled   BOOLEAN NOT NULL DEFAULT TRUE,

  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ
);

-- ------------------------------------------------------------
-- 2. life_signals — unified event layer
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS life_signals (
  id                TEXT PRIMARY KEY,
  user_id           TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  domain            TEXT NOT NULL CHECK (domain IN ('focus', 'health', 'finance', 'relationship', 'story')),
  signal_type       TEXT NOT NULL,
  source_app        TEXT NOT NULL,
  source_record_id  TEXT,
  occurred_at       TIMESTAMPTZ NOT NULL,
  ingested_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  payload           JSONB NOT NULL DEFAULT '{}'::jsonb,
  confidence        NUMERIC(4, 3) CHECK (confidence IS NULL OR (confidence >= 0 AND confidence <= 1)),
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at        TIMESTAMPTZ
);

-- ------------------------------------------------------------
-- 3. daily_life_snapshots — per-user daily context
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS daily_life_snapshots (
  id                    TEXT PRIMARY KEY,
  user_id               TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  snapshot_date         DATE NOT NULL,
  timezone              TEXT NOT NULL DEFAULT 'UTC',
  focus_summary         JSONB,
  health_summary        JSONB,
  finance_summary       JSONB,
  relationship_summary  JSONB,
  story_summary         JSONB,
  cross_pillar_notes    JSONB,
  hp_score              NUMERIC(5, 2) CHECK (hp_score IS NULL OR (hp_score >= 0 AND hp_score <= 100)),
  mp_score              NUMERIC(5, 2) CHECK (mp_score IS NULL OR (mp_score >= 0 AND mp_score <= 100)),
  pillar_scores         JSONB NOT NULL DEFAULT '{"focus":null,"finance":null,"health":null,"relationship":null,"story":null}'::jsonb,
  xp_delta              INTEGER NOT NULL DEFAULT 0 CHECK (xp_delta >= 0),
  active_statuses       JSONB NOT NULL DEFAULT '[]'::jsonb,
  rpg_state             JSONB NOT NULL DEFAULT '{}'::jsonb,
  generated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at            TIMESTAMPTZ,
  UNIQUE (user_id, snapshot_date)
);

-- Additive upgrades if an earlier revision of this contract was already applied.
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS hp_score NUMERIC(5, 2);
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS mp_score NUMERIC(5, 2);
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS pillar_scores JSONB NOT NULL DEFAULT '{"focus":null,"finance":null,"health":null,"relationship":null,"story":null}'::jsonb;
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS xp_delta INTEGER NOT NULL DEFAULT 0;
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS active_statuses JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE daily_life_snapshots ADD COLUMN IF NOT EXISTS rpg_state JSONB NOT NULL DEFAULT '{}'::jsonb;

-- Migrate legacy penalty column if an earlier contract revision created it.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'daily_life_snapshots'
      AND column_name = 'active_penalties'
  ) THEN
    IF NOT EXISTS (
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = 'public'
        AND table_name = 'daily_life_snapshots'
        AND column_name = 'active_statuses'
    ) THEN
      ALTER TABLE daily_life_snapshots RENAME COLUMN active_penalties TO active_statuses;
    ELSE
      UPDATE daily_life_snapshots
      SET active_statuses = active_penalties
      WHERE active_statuses = '[]'::jsonb
        AND active_penalties IS NOT NULL
        AND active_penalties <> '[]'::jsonb;
      ALTER TABLE daily_life_snapshots DROP COLUMN active_penalties;
    END IF;
  END IF;
END $$;

-- ------------------------------------------------------------
-- 4. Privacy helper functions
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION antyo_privacy_row(p_user_id TEXT)
RETURNS domain_privacy_settings AS $$
  SELECT *
  FROM domain_privacy_settings
  WHERE user_id = p_user_id
    AND deleted_at IS NULL;
$$ LANGUAGE SQL STABLE;

CREATE OR REPLACE FUNCTION antyo_sabbath_active(p_user_id TEXT)
RETURNS BOOLEAN AS $$
  SELECT COALESCE(
    (SELECT sabbath_mode_enabled
     FROM domain_privacy_settings
     WHERE user_id = p_user_id
       AND deleted_at IS NULL),
    FALSE
  );
$$ LANGUAGE SQL STABLE;

CREATE OR REPLACE FUNCTION antyo_domain_ingest_allowed(p_user_id TEXT, p_domain TEXT)
RETURNS BOOLEAN AS $$
DECLARE
  settings domain_privacy_settings;
BEGIN
  IF antyo_sabbath_active(p_user_id) THEN
    RETURN FALSE;
  END IF;

  SELECT * INTO settings FROM antyo_privacy_row(p_user_id);
  IF NOT FOUND THEN
    RETURN TRUE;
  END IF;

  RETURN CASE p_domain
    WHEN 'focus' THEN settings.focus_ingest_enabled
    WHEN 'health' THEN settings.health_ingest_enabled
    WHEN 'finance' THEN settings.finance_ingest_enabled
    WHEN 'relationship' THEN settings.relationship_ingest_enabled
    WHEN 'story' THEN settings.story_ingest_enabled
    ELSE FALSE
  END;
END;
$$ LANGUAGE plpgsql STABLE;

CREATE OR REPLACE FUNCTION antyo_domain_ai_read_allowed(p_user_id TEXT, p_domain TEXT)
RETURNS BOOLEAN AS $$
DECLARE
  settings domain_privacy_settings;
BEGIN
  IF antyo_sabbath_active(p_user_id) THEN
    RETURN FALSE;
  END IF;

  SELECT * INTO settings FROM antyo_privacy_row(p_user_id);
  IF NOT FOUND THEN
    -- Defaults: relationship + story AI-read off until opt-in
    RETURN p_domain IN ('focus', 'health', 'finance');
  END IF;

  RETURN CASE p_domain
    WHEN 'focus' THEN settings.focus_ai_read_enabled
    WHEN 'health' THEN settings.health_ai_read_enabled
    WHEN 'finance' THEN settings.finance_ai_read_enabled
    WHEN 'relationship' THEN settings.relationship_ai_read_enabled
    WHEN 'story' THEN settings.story_ai_read_enabled
    ELSE FALSE
  END;
END;
$$ LANGUAGE plpgsql STABLE;

CREATE OR REPLACE FUNCTION antyo_domain_gamification_allowed(p_user_id TEXT, p_domain TEXT)
RETURNS BOOLEAN AS $$
DECLARE
  settings domain_privacy_settings;
BEGIN
  IF antyo_sabbath_active(p_user_id) THEN
    RETURN FALSE;
  END IF;

  SELECT * INTO settings FROM antyo_privacy_row(p_user_id);
  IF NOT FOUND THEN
    RETURN TRUE;
  END IF;

  RETURN CASE p_domain
    WHEN 'focus' THEN settings.focus_gamification_enabled
    WHEN 'health' THEN settings.health_gamification_enabled
    WHEN 'finance' THEN settings.finance_gamification_enabled
    WHEN 'relationship' THEN settings.relationship_gamification_enabled
    WHEN 'story' THEN settings.story_gamification_enabled
    ELSE FALSE
  END;
END;
$$ LANGUAGE plpgsql STABLE;

-- ------------------------------------------------------------
-- 5. Write guards (Sabbath + ingest flags)
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION antyo_guard_life_signal_write()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.user_id IS DISTINCT FROM requesting_user_id()
     AND requesting_user_id() IS NOT NULL THEN
    RAISE EXCEPTION 'life_signals.user_id must match requesting_user_id()';
  END IF;

  IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.deleted_at IS NULL) THEN
    IF NOT antyo_domain_ingest_allowed(NEW.user_id, NEW.domain) THEN
      RAISE EXCEPTION 'Signal ingestion paused for domain % (privacy or Sabbath Mode)', NEW.domain;
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION antyo_guard_snapshot_write()
RETURNS TRIGGER AS $$
BEGIN
  IF antyo_sabbath_active(NEW.user_id) THEN
    RAISE EXCEPTION 'Snapshot generation paused (Sabbath Mode)';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS guard_life_signal_write ON life_signals;
CREATE TRIGGER guard_life_signal_write
  BEFORE INSERT OR UPDATE ON life_signals
  FOR EACH ROW EXECUTE FUNCTION antyo_guard_life_signal_write();

DROP TRIGGER IF EXISTS guard_snapshot_write ON daily_life_snapshots;
CREATE TRIGGER guard_snapshot_write
  BEFORE INSERT OR UPDATE ON daily_life_snapshots
  FOR EACH ROW EXECUTE FUNCTION antyo_guard_snapshot_write();

-- ------------------------------------------------------------
-- 6. RLS
-- ------------------------------------------------------------

ALTER TABLE domain_privacy_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE life_signals ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_life_snapshots ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own privacy settings" ON domain_privacy_settings;
CREATE POLICY "Users manage own privacy settings"
  ON domain_privacy_settings FOR ALL
  USING (user_id = requesting_user_id())
  WITH CHECK (user_id = requesting_user_id());

DROP POLICY IF EXISTS "Users read own life signals" ON life_signals;
CREATE POLICY "Users read own life signals"
  ON life_signals FOR SELECT
  USING (user_id = requesting_user_id() AND deleted_at IS NULL);

DROP POLICY IF EXISTS "Users insert own life signals" ON life_signals;
CREATE POLICY "Users insert own life signals"
  ON life_signals FOR INSERT
  WITH CHECK (
    user_id = requesting_user_id()
    AND antyo_domain_ingest_allowed(user_id, domain)
  );

DROP POLICY IF EXISTS "Users update own life signals" ON life_signals;
CREATE POLICY "Users update own life signals"
  ON life_signals FOR UPDATE
  USING (user_id = requesting_user_id())
  WITH CHECK (user_id = requesting_user_id());

DROP POLICY IF EXISTS "Users read own daily snapshots" ON daily_life_snapshots;
CREATE POLICY "Users read own daily snapshots"
  ON daily_life_snapshots FOR SELECT
  USING (user_id = requesting_user_id() AND deleted_at IS NULL);

DROP POLICY IF EXISTS "Users write own daily snapshots" ON daily_life_snapshots;
CREATE POLICY "Users write own daily snapshots"
  ON daily_life_snapshots FOR INSERT
  WITH CHECK (
    user_id = requesting_user_id()
    AND NOT antyo_sabbath_active(user_id)
  );

DROP POLICY IF EXISTS "Users update own daily snapshots" ON daily_life_snapshots;
CREATE POLICY "Users update own daily snapshots"
  ON daily_life_snapshots FOR UPDATE
  USING (user_id = requesting_user_id())
  WITH CHECK (
    user_id = requesting_user_id()
    AND NOT antyo_sabbath_active(user_id)
  );

GRANT ALL ON domain_privacy_settings TO authenticated;
GRANT ALL ON life_signals TO authenticated;
GRANT ALL ON daily_life_snapshots TO authenticated;

-- ------------------------------------------------------------
-- 7. Indexes
-- ------------------------------------------------------------

CREATE INDEX IF NOT EXISTS idx_life_signals_user_occurred
  ON life_signals (user_id, occurred_at DESC)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_life_signals_user_domain_occurred
  ON life_signals (user_id, domain, occurred_at DESC)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_life_signals_user_type
  ON life_signals (user_id, signal_type)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_daily_snapshots_user_date
  ON daily_life_snapshots (user_id, snapshot_date DESC)
  WHERE deleted_at IS NULL;

-- ------------------------------------------------------------
-- 8. updated_at triggers
-- ------------------------------------------------------------

DROP TRIGGER IF EXISTS set_updated_at ON domain_privacy_settings;
CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON domain_privacy_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS set_updated_at ON life_signals;
CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON life_signals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS set_updated_at ON daily_life_snapshots;
CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON daily_life_snapshots
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ------------------------------------------------------------
-- 9. Read-only companion helpers (JWT-scoped)
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION get_daily_snapshot(p_date DATE)
RETURNS JSONB AS $$
DECLARE
  uid TEXT := requesting_user_id();
  snap daily_life_snapshots;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF antyo_sabbath_active(uid) THEN
    RETURN jsonb_build_object('paused', TRUE, 'reason', 'sabbath_mode', 'date', p_date);
  END IF;

  SELECT * INTO snap
  FROM daily_life_snapshots
  WHERE user_id = uid
    AND snapshot_date = p_date
    AND deleted_at IS NULL;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('date', p_date, 'found', FALSE);
  END IF;

  RETURN jsonb_build_object(
    'date', snap.snapshot_date,
    'timezone', snap.timezone,
    'found', TRUE,
    'focus', CASE WHEN antyo_domain_ai_read_allowed(uid, 'focus') THEN snap.focus_summary ELSE NULL END,
    'health', CASE WHEN antyo_domain_ai_read_allowed(uid, 'health') THEN snap.health_summary ELSE NULL END,
    'finance', CASE WHEN antyo_domain_ai_read_allowed(uid, 'finance') THEN snap.finance_summary ELSE NULL END,
    'relationship', CASE WHEN antyo_domain_ai_read_allowed(uid, 'relationship') THEN snap.relationship_summary ELSE NULL END,
    'story', CASE WHEN antyo_domain_ai_read_allowed(uid, 'story') THEN snap.story_summary ELSE NULL END,
    'cross_pillar_notes', snap.cross_pillar_notes,
    'hp_score', CASE WHEN antyo_domain_ai_read_allowed(uid, 'health') THEN snap.hp_score ELSE NULL END,
    'mp_score', CASE WHEN antyo_domain_ai_read_allowed(uid, 'health') THEN snap.mp_score ELSE NULL END,
    'pillar_scores', snap.pillar_scores,
    'xp_delta', snap.xp_delta,
    'active_statuses', snap.active_statuses,
    'rpg_state', snap.rpg_state
  );
END;
$$ LANGUAGE plpgsql STABLE;

CREATE OR REPLACE FUNCTION get_recent_signals(
  p_domains TEXT[] DEFAULT NULL,
  p_since TIMESTAMPTZ DEFAULT (NOW() - INTERVAL '7 days'),
  p_limit INTEGER DEFAULT 50
)
RETURNS JSONB AS $$
DECLARE
  uid TEXT := requesting_user_id();
  capped INTEGER := LEAST(GREATEST(COALESCE(p_limit, 50), 1), 200);
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF antyo_sabbath_active(uid) THEN
    RETURN jsonb_build_object('paused', TRUE, 'reason', 'sabbath_mode', 'signals', '[]'::jsonb);
  END IF;

  RETURN jsonb_build_object(
    'paused', FALSE,
    'signals', COALESCE((
      SELECT jsonb_agg(row_to_json(s)::jsonb ORDER BY s.occurred_at DESC)
      FROM (
        SELECT id, domain, signal_type, source_app, source_record_id, occurred_at, payload, confidence
        FROM life_signals
        WHERE user_id = uid
          AND deleted_at IS NULL
          AND occurred_at >= p_since
          AND (p_domains IS NULL OR domain = ANY (p_domains))
          AND antyo_domain_ai_read_allowed(uid, domain)
        ORDER BY occurred_at DESC
        LIMIT capped
      ) s
    ), '[]'::jsonb)
  );
END;
$$ LANGUAGE plpgsql STABLE;

CREATE OR REPLACE FUNCTION get_cross_pillar_context(p_lookback_days INTEGER DEFAULT 7)
RETURNS JSONB AS $$
DECLARE
  uid TEXT := requesting_user_id();
  days INTEGER := LEAST(GREATEST(COALESCE(p_lookback_days, 7), 1), 28);
  since_ts TIMESTAMPTZ := NOW() - make_interval(days => days);
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF antyo_sabbath_active(uid) THEN
    RETURN jsonb_build_object('paused', TRUE, 'reason', 'sabbath_mode');
  END IF;

  RETURN jsonb_build_object(
    'paused', FALSE,
    'lookback_days', days,
    'privacy', (
      SELECT to_jsonb(p) - 'user_id'
      FROM domain_privacy_settings p
      WHERE p.user_id = uid AND p.deleted_at IS NULL
    ),
    'snapshots', COALESCE((
      SELECT jsonb_agg(get_daily_snapshot(d::date) ORDER BY d)
      FROM generate_series(
        (CURRENT_DATE - (days - 1)),
        CURRENT_DATE,
        INTERVAL '1 day'
      ) AS d
    ), '[]'::jsonb),
    'signals', get_recent_signals(NULL, since_ts, 200)
  );
END;
$$ LANGUAGE plpgsql STABLE;

GRANT EXECUTE ON FUNCTION get_daily_snapshot(DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION get_recent_signals(TEXT[], TIMESTAMPTZ, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION get_cross_pillar_context(INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION antyo_sabbath_active(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION antyo_domain_ingest_allowed(TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION antyo_domain_ai_read_allowed(TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION antyo_domain_gamification_allowed(TEXT, TEXT) TO authenticated;

-- ============================================================
-- DONE. Shared brain tables, privacy guards, companion reads.
-- ============================================================
