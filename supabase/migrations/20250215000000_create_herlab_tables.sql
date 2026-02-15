-- HerLab Supabase Migration: Create tables with user_id and RLS
-- Run this in Supabase SQL Editor or via Supabase CLI

-- Enable UUID extension if not exists
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- PROFILES
-- =============================================================================
CREATE TABLE IF NOT EXISTS profiles (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT,
  age TEXT,
  height TEXT,
  weight TEXT,
  location TEXT,
  life_stage TEXT,
  birth_control TEXT,
  due_date DATE,
  weeks_pregnant TEXT,
  trimester TEXT,
  concerns JSONB DEFAULT '[]',
  water_goal INTEGER DEFAULT 2500,
  sleep_goal NUMERIC(3,1) DEFAULT 8,
  onboarded BOOLEAN DEFAULT false,
  blood_seen BOOLEAN DEFAULT false,
  theme TEXT DEFAULT 'dark',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- WEIGHTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS weights (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  val NUMERIC(5,2) NOT NULL,
  date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- =============================================================================
-- PERIOD_DAYS
-- =============================================================================
CREATE TABLE IF NOT EXISTS period_days (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  period_date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, period_date)
);

-- =============================================================================
-- CYCLE_SETTINGS
-- =============================================================================
CREATE TABLE IF NOT EXISTS cycle_settings (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  cycle_len INTEGER NOT NULL DEFAULT 28,
  period_len INTEGER NOT NULL DEFAULT 5,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- SYMPTOM_LOG
-- =============================================================================
CREATE TABLE IF NOT EXISTS symptom_log (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  log_date DATE NOT NULL,
  log_time TEXT,
  symptoms JSONB NOT NULL DEFAULT '[]',
  notes TEXT,
  energy TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- PHOTOS
-- =============================================================================
CREATE TABLE IF NOT EXISTS photos (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  data TEXT NOT NULL,
  date DATE NOT NULL,
  label TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- JOURNAL_ENTRIES
-- =============================================================================
CREATE TABLE IF NOT EXISTS journal_entries (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  text TEXT NOT NULL,
  mood TEXT,
  entry_date DATE NOT NULL,
  entry_time TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- BLOOD_RESULTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS blood_results (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  value TEXT NOT NULL,
  unit TEXT,
  range_text TEXT,
  result_date DATE NOT NULL,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- CARE_TEAM
-- =============================================================================
CREATE TABLE IF NOT EXISTS care_team (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  specialty TEXT,
  clinic TEXT,
  phone TEXT,
  notes TEXT,
  added DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- WATER_LOG
-- =============================================================================
CREATE TABLE IF NOT EXISTS water_log (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  log_date DATE NOT NULL,
  ml INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, log_date)
);

-- =============================================================================
-- SLEEP_LOG
-- =============================================================================
CREATE TABLE IF NOT EXISTS sleep_log (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  hours NUMERIC(4,2) NOT NULL,
  log_date DATE NOT NULL,
  quality INTEGER,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- FITNESS_ANSWERS
-- =============================================================================
CREATE TABLE IF NOT EXISTS fitness_answers (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  answers JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- MEASUREMENTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS measurements (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  meas_date DATE NOT NULL,
  chest NUMERIC,
  waist NUMERIC,
  hips NUMERIC,
  thigh_l NUMERIC,
  thigh_r NUMERIC,
  bicep_l NUMERIC,
  bicep_r NUMERIC,
  calf_l NUMERIC,
  calf_r NUMERIC,
  neck NUMERIC,
  shoulders NUMERIC,
  forearm NUMERIC,
  bf NUMERIC,
  lean NUMERIC,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- RECEIPTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS receipts (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  amount NUMERIC(10,2) NOT NULL,
  receipt_date DATE NOT NULL,
  category TEXT,
  desc_text TEXT,
  provider TEXT,
  rebate NUMERIC(10,2) DEFAULT 0,
  hf_rebate NUMERIC(10,2) DEFAULT 0,
  out_of_pocket NUMERIC(10,2),
  photo TEXT,
  notes TEXT,
  claimable BOOLEAN DEFAULT false,
  claimed BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- REMINDERS (one row per user, JSONB for settings)
-- =============================================================================
CREATE TABLE IF NOT EXISTS reminders (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  settings JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- EVENTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS events (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  event_date DATE NOT NULL,
  duration INTEGER DEFAULT 1,
  overlap JSONB DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- PERSONAL_BESTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS personal_bests (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category TEXT,
  name TEXT NOT NULL,
  value TEXT NOT NULL,
  unit TEXT,
  pb_date DATE,
  location TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- MEDICATIONS
-- =============================================================================
CREATE TABLE IF NOT EXISTS medications (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  dose TEXT,
  freq TEXT,
  time TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- DIAGNOSES (used in app, migrating for completeness)
-- =============================================================================
CREATE TABLE IF NOT EXISTS diagnoses (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  type TEXT,
  status TEXT,
  notes TEXT,
  dx_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- HERBAL (pet/gamification data)
-- =============================================================================
CREATE TABLE IF NOT EXISTS herbal_data (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  data JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- INDEXES
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_weights_user_date ON weights(user_id, date);
CREATE INDEX IF NOT EXISTS idx_period_days_user ON period_days(user_id, period_date);
CREATE INDEX IF NOT EXISTS idx_symptom_log_user ON symptom_log(user_id, log_date DESC);
CREATE INDEX IF NOT EXISTS idx_photos_user ON photos(user_id);
CREATE INDEX IF NOT EXISTS idx_journal_user ON journal_entries(user_id, entry_date DESC);
CREATE INDEX IF NOT EXISTS idx_blood_results_user ON blood_results(user_id, result_date DESC);
CREATE INDEX IF NOT EXISTS idx_care_team_user ON care_team(user_id);
CREATE INDEX IF NOT EXISTS idx_water_log_user ON water_log(user_id, log_date);
CREATE INDEX IF NOT EXISTS idx_sleep_log_user ON sleep_log(user_id, log_date DESC);
CREATE INDEX IF NOT EXISTS idx_measurements_user ON measurements(user_id, meas_date DESC);
CREATE INDEX IF NOT EXISTS idx_receipts_user ON receipts(user_id, receipt_date DESC);
CREATE INDEX IF NOT EXISTS idx_events_user ON events(user_id, event_date);
CREATE INDEX IF NOT EXISTS idx_personal_bests_user ON personal_bests(user_id);
CREATE INDEX IF NOT EXISTS idx_medications_user ON medications(user_id);
CREATE INDEX IF NOT EXISTS idx_diagnoses_user ON diagnoses(user_id);

-- =============================================================================
-- ROW LEVEL SECURITY
-- =============================================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE weights ENABLE ROW LEVEL SECURITY;
ALTER TABLE period_days ENABLE ROW LEVEL SECURITY;
ALTER TABLE cycle_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE symptom_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE journal_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE blood_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE care_team ENABLE ROW LEVEL SECURITY;
ALTER TABLE water_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE sleep_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE fitness_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE measurements ENABLE ROW LEVEL SECURITY;
ALTER TABLE receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE personal_bests ENABLE ROW LEVEL SECURITY;
ALTER TABLE medications ENABLE ROW LEVEL SECURITY;
ALTER TABLE diagnoses ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal_data ENABLE ROW LEVEL SECURITY;

-- RLS Policies: users can only read/write their own rows (DROP IF EXISTS makes migration idempotent)
DROP POLICY IF EXISTS "profiles_select" ON profiles;
DROP POLICY IF EXISTS "profiles_insert" ON profiles;
DROP POLICY IF EXISTS "profiles_update" ON profiles;
DROP POLICY IF EXISTS "profiles_delete" ON profiles;
CREATE POLICY "profiles_select" ON profiles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "profiles_insert" ON profiles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "profiles_update" ON profiles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "profiles_delete" ON profiles FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "weights_select" ON weights;
DROP POLICY IF EXISTS "weights_insert" ON weights;
DROP POLICY IF EXISTS "weights_update" ON weights;
DROP POLICY IF EXISTS "weights_delete" ON weights;
CREATE POLICY "weights_select" ON weights FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "weights_insert" ON weights FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "weights_update" ON weights FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "weights_delete" ON weights FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "period_days_select" ON period_days;
DROP POLICY IF EXISTS "period_days_insert" ON period_days;
DROP POLICY IF EXISTS "period_days_update" ON period_days;
DROP POLICY IF EXISTS "period_days_delete" ON period_days;
CREATE POLICY "period_days_select" ON period_days FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "period_days_insert" ON period_days FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "period_days_update" ON period_days FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "period_days_delete" ON period_days FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "cycle_settings_select" ON cycle_settings;
DROP POLICY IF EXISTS "cycle_settings_insert" ON cycle_settings;
DROP POLICY IF EXISTS "cycle_settings_update" ON cycle_settings;
DROP POLICY IF EXISTS "cycle_settings_delete" ON cycle_settings;
CREATE POLICY "cycle_settings_select" ON cycle_settings FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "cycle_settings_insert" ON cycle_settings FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "cycle_settings_update" ON cycle_settings FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "cycle_settings_delete" ON cycle_settings FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "symptom_log_select" ON symptom_log;
DROP POLICY IF EXISTS "symptom_log_insert" ON symptom_log;
DROP POLICY IF EXISTS "symptom_log_update" ON symptom_log;
DROP POLICY IF EXISTS "symptom_log_delete" ON symptom_log;
CREATE POLICY "symptom_log_select" ON symptom_log FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "symptom_log_insert" ON symptom_log FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "symptom_log_update" ON symptom_log FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "symptom_log_delete" ON symptom_log FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "photos_select" ON photos;
DROP POLICY IF EXISTS "photos_insert" ON photos;
DROP POLICY IF EXISTS "photos_update" ON photos;
DROP POLICY IF EXISTS "photos_delete" ON photos;
CREATE POLICY "photos_select" ON photos FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "photos_insert" ON photos FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "photos_update" ON photos FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "photos_delete" ON photos FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "journal_entries_select" ON journal_entries;
DROP POLICY IF EXISTS "journal_entries_insert" ON journal_entries;
DROP POLICY IF EXISTS "journal_entries_update" ON journal_entries;
DROP POLICY IF EXISTS "journal_entries_delete" ON journal_entries;
CREATE POLICY "journal_entries_select" ON journal_entries FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "journal_entries_insert" ON journal_entries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "journal_entries_update" ON journal_entries FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "journal_entries_delete" ON journal_entries FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "blood_results_select" ON blood_results;
DROP POLICY IF EXISTS "blood_results_insert" ON blood_results;
DROP POLICY IF EXISTS "blood_results_update" ON blood_results;
DROP POLICY IF EXISTS "blood_results_delete" ON blood_results;
CREATE POLICY "blood_results_select" ON blood_results FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "blood_results_insert" ON blood_results FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "blood_results_update" ON blood_results FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "blood_results_delete" ON blood_results FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "care_team_select" ON care_team;
DROP POLICY IF EXISTS "care_team_insert" ON care_team;
DROP POLICY IF EXISTS "care_team_update" ON care_team;
DROP POLICY IF EXISTS "care_team_delete" ON care_team;
CREATE POLICY "care_team_select" ON care_team FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "care_team_insert" ON care_team FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "care_team_update" ON care_team FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "care_team_delete" ON care_team FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "water_log_select" ON water_log;
DROP POLICY IF EXISTS "water_log_insert" ON water_log;
DROP POLICY IF EXISTS "water_log_update" ON water_log;
DROP POLICY IF EXISTS "water_log_delete" ON water_log;
CREATE POLICY "water_log_select" ON water_log FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "water_log_insert" ON water_log FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "water_log_update" ON water_log FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "water_log_delete" ON water_log FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "sleep_log_select" ON sleep_log;
DROP POLICY IF EXISTS "sleep_log_insert" ON sleep_log;
DROP POLICY IF EXISTS "sleep_log_update" ON sleep_log;
DROP POLICY IF EXISTS "sleep_log_delete" ON sleep_log;
CREATE POLICY "sleep_log_select" ON sleep_log FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "sleep_log_insert" ON sleep_log FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "sleep_log_update" ON sleep_log FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "sleep_log_delete" ON sleep_log FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "fitness_answers_select" ON fitness_answers;
DROP POLICY IF EXISTS "fitness_answers_insert" ON fitness_answers;
DROP POLICY IF EXISTS "fitness_answers_update" ON fitness_answers;
DROP POLICY IF EXISTS "fitness_answers_delete" ON fitness_answers;
CREATE POLICY "fitness_answers_select" ON fitness_answers FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "fitness_answers_insert" ON fitness_answers FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "fitness_answers_update" ON fitness_answers FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "fitness_answers_delete" ON fitness_answers FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "measurements_select" ON measurements;
DROP POLICY IF EXISTS "measurements_insert" ON measurements;
DROP POLICY IF EXISTS "measurements_update" ON measurements;
DROP POLICY IF EXISTS "measurements_delete" ON measurements;
CREATE POLICY "measurements_select" ON measurements FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "measurements_insert" ON measurements FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "measurements_update" ON measurements FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "measurements_delete" ON measurements FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "receipts_select" ON receipts;
DROP POLICY IF EXISTS "receipts_insert" ON receipts;
DROP POLICY IF EXISTS "receipts_update" ON receipts;
DROP POLICY IF EXISTS "receipts_delete" ON receipts;
CREATE POLICY "receipts_select" ON receipts FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "receipts_insert" ON receipts FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "receipts_update" ON receipts FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "receipts_delete" ON receipts FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "reminders_select" ON reminders;
DROP POLICY IF EXISTS "reminders_insert" ON reminders;
DROP POLICY IF EXISTS "reminders_update" ON reminders;
DROP POLICY IF EXISTS "reminders_delete" ON reminders;
CREATE POLICY "reminders_select" ON reminders FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "reminders_insert" ON reminders FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "reminders_update" ON reminders FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "reminders_delete" ON reminders FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "events_select" ON events;
DROP POLICY IF EXISTS "events_insert" ON events;
DROP POLICY IF EXISTS "events_update" ON events;
DROP POLICY IF EXISTS "events_delete" ON events;
CREATE POLICY "events_select" ON events FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "events_insert" ON events FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "events_update" ON events FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "events_delete" ON events FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "personal_bests_select" ON personal_bests;
DROP POLICY IF EXISTS "personal_bests_insert" ON personal_bests;
DROP POLICY IF EXISTS "personal_bests_update" ON personal_bests;
DROP POLICY IF EXISTS "personal_bests_delete" ON personal_bests;
CREATE POLICY "personal_bests_select" ON personal_bests FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "personal_bests_insert" ON personal_bests FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "personal_bests_update" ON personal_bests FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "personal_bests_delete" ON personal_bests FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "medications_select" ON medications;
DROP POLICY IF EXISTS "medications_insert" ON medications;
DROP POLICY IF EXISTS "medications_update" ON medications;
DROP POLICY IF EXISTS "medications_delete" ON medications;
CREATE POLICY "medications_select" ON medications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "medications_insert" ON medications FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "medications_update" ON medications FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "medications_delete" ON medications FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "diagnoses_select" ON diagnoses;
DROP POLICY IF EXISTS "diagnoses_insert" ON diagnoses;
DROP POLICY IF EXISTS "diagnoses_update" ON diagnoses;
DROP POLICY IF EXISTS "diagnoses_delete" ON diagnoses;
CREATE POLICY "diagnoses_select" ON diagnoses FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "diagnoses_insert" ON diagnoses FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "diagnoses_update" ON diagnoses FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "diagnoses_delete" ON diagnoses FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "herbal_data_select" ON herbal_data;
DROP POLICY IF EXISTS "herbal_data_insert" ON herbal_data;
DROP POLICY IF EXISTS "herbal_data_update" ON herbal_data;
DROP POLICY IF EXISTS "herbal_data_delete" ON herbal_data;
CREATE POLICY "herbal_data_select" ON herbal_data FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "herbal_data_insert" ON herbal_data FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "herbal_data_update" ON herbal_data FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "herbal_data_delete" ON herbal_data FOR DELETE USING (auth.uid() = user_id);
