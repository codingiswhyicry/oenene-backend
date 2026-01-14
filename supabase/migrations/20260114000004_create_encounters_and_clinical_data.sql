-- Migration: Create Encounters and Related Clinical Data Tables
-- Description: Encounter tracking with vital signs, wounds, and social assessments
-- Created: 2026-01-14

-- ============================================================================
-- Encounters Table
-- ============================================================================
CREATE TABLE encounters (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,

  -- Who & When
  provider_id UUID NOT NULL REFERENCES users(id),
  encounter_date DATE NOT NULL DEFAULT CURRENT_DATE,
  encounter_time TIME,

  -- Location (optional, no GPS coordinates)
  location_description TEXT, -- "Near downtown library" - user-entered text only

  -- Chief Complaint
  chief_complaint TEXT,
  severity severity_type,

  -- Quick-pick symptoms (stored as array)
  symptoms TEXT[],

  -- Clinical Notes (SOAP format)
  subjective_notes TEXT, -- Patient's description
  objective_notes TEXT, -- Provider observations
  assessment TEXT,
  plan TEXT,

  -- Follow-up needed
  follow_up_needed BOOLEAN DEFAULT false,
  follow_up_notes TEXT,

  -- Status
  is_draft BOOLEAN DEFAULT false,

  -- Sync tracking
  synced_at TIMESTAMPTZ,
  local_id VARCHAR(255), -- Device-local UUID for offline sync

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  updated_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for encounters
CREATE INDEX idx_encounters_organization ON encounters(organization_id);
CREATE INDEX idx_encounters_person ON encounters(person_id);
CREATE INDEX idx_encounters_provider ON encounters(provider_id);
CREATE INDEX idx_encounters_date ON encounters(encounter_date DESC);
CREATE INDEX idx_encounters_severity ON encounters(severity);
CREATE INDEX idx_encounters_draft ON encounters(is_draft);
CREATE INDEX idx_encounters_sync ON encounters(synced_at);

-- ============================================================================
-- Vital Signs Table
-- ============================================================================
CREATE TABLE vital_signs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  encounter_id UUID NOT NULL REFERENCES encounters(id) ON DELETE CASCADE,

  -- Vitals (all optional)
  blood_pressure_systolic INTEGER,
  blood_pressure_diastolic INTEGER,
  heart_rate INTEGER,
  respiratory_rate INTEGER,
  temperature_f DECIMAL(4,1),
  oxygen_saturation INTEGER, -- SpO2 percentage
  pain_scale INTEGER CHECK (pain_scale >= 0 AND pain_scale <= 10), -- 0-10

  -- Blood sugar
  blood_glucose INTEGER,

  notes TEXT,

  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for vital_signs
CREATE INDEX idx_vitals_encounter ON vital_signs(encounter_id);

-- ============================================================================
-- Wounds Table
-- ============================================================================
CREATE TABLE wounds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  encounter_id UUID NOT NULL REFERENCES encounters(id) ON DELETE CASCADE,

  -- Wound details
  wound_type VARCHAR(100), -- 'laceration', 'abscess', 'ulcer', 'burn', 'surgical', 'other'
  body_location VARCHAR(100), -- 'left_foot', 'right_hand', 'abdomen', etc.
  size_cm DECIMAL(5,2), -- Diameter or longest dimension

  -- Assessment
  description TEXT,
  severity severity_type,
  signs_of_infection BOOLEAN DEFAULT false,
  requires_specialist BOOLEAN DEFAULT false,

  -- Treatment
  treatment_provided TEXT,

  -- Status
  is_healed BOOLEAN DEFAULT false,
  is_major_problem BOOLEAN DEFAULT false, -- Flagged as critical issue

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for wounds
CREATE INDEX idx_wounds_person ON wounds(person_id);
CREATE INDEX idx_wounds_encounter ON wounds(encounter_id);
CREATE INDEX idx_wounds_severity ON wounds(severity);
CREATE INDEX idx_wounds_major ON wounds(is_major_problem);
CREATE INDEX idx_wounds_healed ON wounds(is_healed);

-- ============================================================================
-- Social Assessments Table
-- ============================================================================
CREATE TABLE social_assessments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  encounter_id UUID NOT NULL REFERENCES encounters(id) ON DELETE CASCADE,

  -- Housing
  housing_status housing_status_type,
  housing_needs TEXT,

  -- Basic Needs
  food_insecurity BOOLEAN,
  needs_clothing BOOLEAN,
  needs_hygiene_supplies BOOLEAN,

  -- Documentation
  has_id BOOLEAN,
  needs_birth_certificate BOOLEAN,
  needs_social_security_card BOOLEAN,

  -- Benefits
  receiving_snap BOOLEAN,
  receiving_ssi_ssdi BOOLEAN,
  needs_benefits_enrollment BOOLEAN,

  -- Mental Health & Substance Use (internal only)
  mental_health_concerns TEXT,
  substance_use_notes TEXT,

  -- Other needs
  transportation_needs TEXT,
  legal_needs TEXT,
  employment_needs TEXT,

  notes TEXT,

  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for social_assessments
CREATE INDEX idx_social_encounter ON social_assessments(encounter_id);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE encounters IS 'Field interactions or clinic visits';
COMMENT ON TABLE vital_signs IS 'Optional vital signs captured during encounters';
COMMENT ON TABLE wounds IS 'Wound or condition entries with progression tracking';
COMMENT ON TABLE social_assessments IS 'Social needs captured during encounters';
COMMENT ON COLUMN encounters.location_description IS 'User-entered text only - no GPS coordinates';
COMMENT ON COLUMN encounters.local_id IS 'Device-local UUID for offline sync';
COMMENT ON COLUMN wounds.is_major_problem IS 'Flagged as critical issue requiring urgent attention';
COMMENT ON COLUMN social_assessments.mental_health_concerns IS 'Internal-only field, not shared with patient';
COMMENT ON COLUMN social_assessments.substance_use_notes IS 'Internal-only field, not shared with patient';
