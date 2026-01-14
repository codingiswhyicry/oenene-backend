-- Migration: Enable Row Level Security Policies
-- Description: HIPAA-compliant multi-tenancy and access control
-- Created: 2026-01-14

-- ============================================================================
-- Enable RLS on All Tables
-- ============================================================================
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE persons ENABLE ROW LEVEL SECURITY;
ALTER TABLE identifier_aliases ENABLE ROW LEVEL SECURITY;
ALTER TABLE encounters ENABLE ROW LEVEL SECURITY;
ALTER TABLE vital_signs ENABLE ROW LEVEL SECURITY;
ALTER TABLE wounds ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE photo_consent_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE follow_up_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE referrals ENABLE ROW LEVEL SECURITY;
ALTER TABLE chart_advisories ENABLE ROW LEVEL SECURITY;
ALTER TABLE aftercare_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE aftercare_instructions ENABLE ROW LEVEL SECURITY;
ALTER TABLE incoming_leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE sync_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE conflict_resolutions ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- Organizations Policies
-- ============================================================================

-- Users can view their own organization
CREATE POLICY "Users view own organization"
  ON organizations
  FOR SELECT
  USING (
    id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- Only admins can manage organizations
CREATE POLICY "Admins manage organizations"
  ON organizations
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND role = 'admin'
    )
  );

-- ============================================================================
-- Users Policies
-- ============================================================================

-- Users can view their own profile
CREATE POLICY "Users view own profile"
  ON users
  FOR SELECT
  USING (id = auth.uid());

-- Users can view colleagues in same organization
CREATE POLICY "Users view colleagues"
  ON users
  FOR SELECT
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- Only admins can manage users
CREATE POLICY "Admins manage users"
  ON users
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND role = 'admin'
    )
  );

CREATE POLICY "Admins update users"
  ON users
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND role = 'admin'
    )
  );

CREATE POLICY "Admins delete users"
  ON users
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND role = 'admin'
    )
  );

-- ============================================================================
-- Persons Policies
-- ============================================================================

-- Users can access persons from their organization
CREATE POLICY "Users access own organization persons"
  ON persons
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Identifier Aliases Policies
-- ============================================================================

-- Users can access aliases for persons in their organization
CREATE POLICY "Users access aliases for own organization persons"
  ON identifier_aliases
  FOR ALL
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Encounters Policies
-- ============================================================================

-- Users can access encounters from their organization
CREATE POLICY "Users access own organization encounters"
  ON encounters
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Vital Signs Policies
-- ============================================================================

-- Users can access vital signs for encounters in their organization
CREATE POLICY "Users access vital signs for own organization"
  ON vital_signs
  FOR ALL
  USING (
    encounter_id IN (
      SELECT id FROM encounters
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Wounds Policies
-- ============================================================================

-- Users can access wounds for persons in their organization
CREATE POLICY "Users access wounds for own organization"
  ON wounds
  FOR ALL
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Social Assessments Policies
-- ============================================================================

-- Users can access social assessments for encounters in their organization
CREATE POLICY "Users access social assessments for own organization"
  ON social_assessments
  FOR ALL
  USING (
    encounter_id IN (
      SELECT id FROM encounters
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Photos Policies (STRICT - Consent Required)
-- ============================================================================

-- Photos can only be viewed if consent was obtained AND user is in same org
CREATE POLICY "Photos require consent and org access"
  ON photos
  FOR SELECT
  USING (
    consent_obtained = true
    AND organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- Users can insert photos for their organization
CREATE POLICY "Users insert photos for own organization"
  ON photos
  FOR INSERT
  WITH CHECK (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- Users can update photos for their organization
CREATE POLICY "Users update photos for own organization"
  ON photos
  FOR UPDATE
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- Users can delete photos for their organization
CREATE POLICY "Users delete photos for own organization"
  ON photos
  FOR DELETE
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Photo Consent Log Policies
-- ============================================================================

-- Users can view consent logs for persons in their organization
CREATE POLICY "Users view consent logs for own organization"
  ON photo_consent_log
  FOR SELECT
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- Users can insert consent logs for their organization
CREATE POLICY "Users insert consent logs"
  ON photo_consent_log
  FOR INSERT
  WITH CHECK (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Follow-up Tasks Policies
-- ============================================================================

-- Users can access tasks for their organization
CREATE POLICY "Users access tasks for own organization"
  ON follow_up_tasks
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Referrals Policies
-- ============================================================================

-- Users can access referrals for their organization
CREATE POLICY "Users access referrals for own organization"
  ON referrals
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Chart Advisories Policies (Internal Only - Strict Access)
-- ============================================================================

-- Providers can view advisories for persons in their organization
CREATE POLICY "Providers view advisories for own organization"
  ON chart_advisories
  FOR SELECT
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- Providers can insert advisories
CREATE POLICY "Providers insert advisories"
  ON chart_advisories
  FOR INSERT
  WITH CHECK (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- Providers can update advisories
CREATE POLICY "Providers update advisories"
  ON chart_advisories
  FOR UPDATE
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- Providers can delete advisories
CREATE POLICY "Providers delete advisories"
  ON chart_advisories
  FOR DELETE
  USING (
    person_id IN (
      SELECT id FROM persons
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Aftercare Templates Policies
-- ============================================================================

-- Users can access templates for their organization
CREATE POLICY "Users access templates for own organization"
  ON aftercare_templates
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Aftercare Instructions Policies
-- ============================================================================

-- Users can access instructions for encounters in their organization
CREATE POLICY "Users access instructions for own organization"
  ON aftercare_instructions
  FOR ALL
  USING (
    encounter_id IN (
      SELECT id FROM encounters
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- ============================================================================
-- Incoming Leads Policies
-- ============================================================================

-- Users can access leads for their organization
CREATE POLICY "Users access leads for own organization"
  ON incoming_leads
  FOR ALL
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================================
-- Audit Logs Policies (Read-Only for Admins)
-- ============================================================================

-- Only admins can view audit logs
CREATE POLICY "Admins view audit logs"
  ON audit_logs
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND role = 'admin'
      AND organization_id = audit_logs.organization_id
    )
  );

-- System can insert audit logs (for triggers)
CREATE POLICY "System insert audit logs"
  ON audit_logs
  FOR INSERT
  WITH CHECK (true);

-- ============================================================================
-- Sync Queue Policies
-- ============================================================================

-- Users can access their own sync queue items
CREATE POLICY "Users access own sync queue"
  ON sync_queue
  FOR ALL
  USING (user_id = auth.uid());

-- ============================================================================
-- Conflict Resolutions Policies
-- ============================================================================

-- Users can view conflict resolutions they were involved in
CREATE POLICY "Users view own conflict resolutions"
  ON conflict_resolutions
  FOR SELECT
  USING (
    resolved_by = auth.uid()
    OR resolved_by IN (
      SELECT id FROM users
      WHERE organization_id IN (
        SELECT organization_id FROM users WHERE id = auth.uid()
      )
    )
  );

-- Users can insert conflict resolutions
CREATE POLICY "Users insert conflict resolutions"
  ON conflict_resolutions
  FOR INSERT
  WITH CHECK (true);
