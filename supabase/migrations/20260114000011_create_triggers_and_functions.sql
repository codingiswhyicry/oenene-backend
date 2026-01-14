-- Migration: Create Triggers and Functions
-- Description: Automatic timestamp updates and helper functions
-- Created: 2026-01-14

-- ============================================================================
-- Function: Update Updated_At Timestamp
-- ============================================================================

-- Function to automatically update the updated_at column
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- Triggers for Updated_At Timestamps
-- ============================================================================

-- Organizations
CREATE TRIGGER update_organizations_updated_at
  BEFORE UPDATE ON organizations
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Users
CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Persons
CREATE TRIGGER update_persons_updated_at
  BEFORE UPDATE ON persons
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Encounters
CREATE TRIGGER update_encounters_updated_at
  BEFORE UPDATE ON encounters
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Wounds
CREATE TRIGGER update_wounds_updated_at
  BEFORE UPDATE ON wounds
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Follow-up Tasks
CREATE TRIGGER update_follow_up_tasks_updated_at
  BEFORE UPDATE ON follow_up_tasks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Referrals
CREATE TRIGGER update_referrals_updated_at
  BEFORE UPDATE ON referrals
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Chart Advisories
CREATE TRIGGER update_chart_advisories_updated_at
  BEFORE UPDATE ON chart_advisories
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Aftercare Templates
CREATE TRIGGER update_aftercare_templates_updated_at
  BEFORE UPDATE ON aftercare_templates
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Incoming Leads
CREATE TRIGGER update_incoming_leads_updated_at
  BEFORE UPDATE ON incoming_leads
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- Function: Increment Template Use Count
-- ============================================================================

-- Function to increment use_count when a template is used
CREATE OR REPLACE FUNCTION increment_template_use_count()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.template_id IS NOT NULL THEN
    UPDATE aftercare_templates
    SET use_count = use_count + 1,
        last_used_at = NOW()
    WHERE id = NEW.template_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to increment template use count
CREATE TRIGGER increment_template_count
  AFTER INSERT ON aftercare_instructions
  FOR EACH ROW
  EXECUTE FUNCTION increment_template_use_count();

-- ============================================================================
-- Function: Log Photo Consent Changes
-- ============================================================================

-- Function to automatically log consent changes
CREATE OR REPLACE FUNCTION log_photo_consent_change()
RETURNS TRIGGER AS $$
BEGIN
  -- Log when consent is granted
  IF (TG_OP = 'INSERT' AND NEW.consent_obtained = true) OR
     (TG_OP = 'UPDATE' AND OLD.consent_obtained = false AND NEW.consent_obtained = true) THEN
    INSERT INTO photo_consent_log (photo_id, person_id, consent_action, consent_method, recorded_by, recorded_at)
    VALUES (NEW.id, NEW.person_id, 'granted', NEW.consent_method, NEW.consent_obtained_by, NEW.consent_obtained_at);
  END IF;

  -- Log when consent is revoked
  IF TG_OP = 'UPDATE' AND OLD.consent_obtained = true AND NEW.consent_obtained = false THEN
    INSERT INTO photo_consent_log (photo_id, person_id, consent_action, consent_method, recorded_by)
    VALUES (NEW.id, NEW.person_id, 'revoked', 'manual', auth.uid());
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to log consent changes
CREATE TRIGGER log_consent_changes
  AFTER INSERT OR UPDATE ON photos
  FOR EACH ROW
  EXECUTE FUNCTION log_photo_consent_change();

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON FUNCTION update_updated_at_column() IS 'Automatically updates the updated_at timestamp on row modification';
COMMENT ON FUNCTION increment_template_use_count() IS 'Tracks how many times an aftercare template has been used';
COMMENT ON FUNCTION log_photo_consent_change() IS 'Automatically creates audit log entries when photo consent is granted or revoked';
