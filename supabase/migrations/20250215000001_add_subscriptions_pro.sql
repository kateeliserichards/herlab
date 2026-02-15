-- Add subscriptions, supplement_protocols, last_seen_version

-- =============================================================================
-- SUBSCRIPTIONS (Stripe)
-- =============================================================================
CREATE TABLE IF NOT EXISTS subscriptions (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  stripe_customer_id TEXT,
  stripe_subscription_id TEXT,
  status TEXT NOT NULL,
  plan TEXT,
  current_period_end TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_user ON subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_subscriptions_stripe ON subscriptions(stripe_customer_id);

ALTER TABLE subscriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "subscriptions_select" ON subscriptions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "subscriptions_insert" ON subscriptions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "subscriptions_update" ON subscriptions FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "subscriptions_delete" ON subscriptions FOR DELETE USING (auth.uid() = user_id);

-- =============================================================================
-- SUPPLEMENT_PROTOCOLS
-- =============================================================================
CREATE TABLE IF NOT EXISTS supplement_protocols (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  protocol JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_supplement_protocols_user ON supplement_protocols(user_id);

ALTER TABLE supplement_protocols ENABLE ROW LEVEL SECURITY;
CREATE POLICY "supplement_protocols_select" ON supplement_protocols FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "supplement_protocols_insert" ON supplement_protocols FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "supplement_protocols_update" ON supplement_protocols FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "supplement_protocols_delete" ON supplement_protocols FOR DELETE USING (auth.uid() = user_id);

-- =============================================================================
-- PROFILES: add last_seen_version for What's New modal
-- =============================================================================
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS last_seen_version TEXT DEFAULT '0';
