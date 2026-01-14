-- Migration: Create Follow-up Tasks, Referrals, and Chart Advisories Tables
-- Description: Task tracking, referral management, and internal notes
-- Created: 2026-01-14

-- ============================================================================
-- Follow-up Tasks Table
-- ============================================================================
CREATE TABLE follow_up_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  encounter_id UUID REFERENCES encounters(id) ON DELETE SET NULL,

  -- Task details
  task_type VARCHAR(50) NOT NULL, -- 'wound_check', 'post_op', 'medication_check', 'locate_patient', 'social_work'
  priority priority_type,

  title VARCHAR(255) NOT NULL,
  description TEXT,

  -- Timing
  due_date DATE,
  due_in_days INTEGER, -- "Check in 3 days"

  -- Assignment
  assigned_to UUID REFERENCES users(id),
  assigned_to_team VARCHAR(50), -- 'clinical', 'social_work', 'general'

  -- Status
  status task_status DEFAULT 'pending',
  attempts INTEGER DEFAULT 0,
  last_attempt_date DATE,
  completed_at TIMESTAMPTZ,
  completed_by UUID REFERENCES users(id),
  completion_notes TEXT,

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for follow_up_tasks
CREATE INDEX idx_followup_organization ON follow_up_tasks(organization_id);
CREATE INDEX idx_followup_person ON follow_up_tasks(person_id);
CREATE INDEX idx_followup_encounter ON follow_up_tasks(encounter_id);
CREATE INDEX idx_followup_assigned ON follow_up_tasks(assigned_to);
CREATE INDEX idx_followup_status ON follow_up_tasks(status);
CREATE INDEX idx_followup_priority ON follow_up_tasks(priority);
CREATE INDEX idx_followup_due ON follow_up_tasks(due_date);
CREATE INDEX idx_followup_person_status ON follow_up_tasks(person_id, status);

-- ============================================================================
-- Referrals Table
-- ============================================================================
CREATE TABLE referrals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  encounter_id UUID REFERENCES encounters(id) ON DELETE SET NULL,

  -- Referral details
  referral_type VARCHAR(50) NOT NULL, -- 'clinical', 'social', 'housing', 'mental_health', 'substance_use'
  referral_to VARCHAR(255) NOT NULL, -- Organization/provider name
  referral_reason TEXT NOT NULL,

  -- Contact info
  contact_name VARCHAR(255),
  contact_phone VARCHAR(20),
  contact_email VARCHAR(255),

  -- Urgency
  urgency priority_type,

  -- Status tracking
  status referral_status DEFAULT 'pending',
  status_notes TEXT,
  appointment_date DATE,

  -- Assignment
  assigned_to UUID REFERENCES users(id),

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for referrals
CREATE INDEX idx_referrals_organization ON referrals(organization_id);
CREATE INDEX idx_referrals_person ON referrals(person_id);
CREATE INDEX idx_referrals_encounter ON referrals(encounter_id);
CREATE INDEX idx_referrals_status ON referrals(status);
CREATE INDEX idx_referrals_urgency ON referrals(urgency);
CREATE INDEX idx_referrals_assigned ON referrals(assigned_to);
CREATE INDEX idx_referrals_org_status ON referrals(organization_id, status);

-- ============================================================================
-- Chart Advisories Table
-- ============================================================================
CREATE TABLE chart_advisories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,

  -- Advisory details
  advisory_type VARCHAR(50) NOT NULL, -- 'safety', 'substance_use', 'medication_sensitivity', 'behavioral', 'other'
  severity priority_type, -- Reusing priority_type: 'low', 'medium', 'high', 'urgent'

  title VARCHAR(255) NOT NULL,
  content TEXT NOT NULL,

  -- Visibility control
  is_active BOOLEAN DEFAULT true,
  expires_at DATE, -- Optional expiration

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  updated_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for chart_advisories
CREATE INDEX idx_advisories_person ON chart_advisories(person_id);
CREATE INDEX idx_advisories_type ON chart_advisories(advisory_type);
CREATE INDEX idx_advisories_severity ON chart_advisories(severity);
CREATE INDEX idx_advisories_active ON chart_advisories(is_active);
CREATE INDEX idx_advisories_person_active ON chart_advisories(person_id, is_active) WHERE is_active = true;

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE follow_up_tasks IS 'Track what needs to happen for a patient';
COMMENT ON TABLE referrals IS 'Clinical and social referrals to external providers';
COMMENT ON TABLE chart_advisories IS 'Internal-only sensitive notes (never shown to patient)';
COMMENT ON COLUMN follow_up_tasks.task_type IS 'Type of follow-up needed (wound check, post-op, locate patient, etc.)';
COMMENT ON COLUMN follow_up_tasks.due_in_days IS 'Alternative to due_date: check in X days from now';
COMMENT ON COLUMN referrals.referral_to IS 'Name of organization or provider being referred to';
COMMENT ON COLUMN chart_advisories.is_active IS 'Set to false to hide advisory without deleting';
COMMENT ON COLUMN chart_advisories.expires_at IS 'Optional expiration date for time-limited advisories';
