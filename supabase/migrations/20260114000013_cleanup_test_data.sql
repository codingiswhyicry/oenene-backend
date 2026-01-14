-- Migration: Cleanup Test Data
-- Description: Removes ALL test data created by seed script
-- Created: 2026-01-14
-- WARNING: This will permanently delete all test data

-- ============================================================================
-- SAFETY CHECK
-- ============================================================================
-- This script targets data with specific test patterns:
-- - Organizations with slug starting with 'test-'
-- - Users with email ending in '@test.oenene.app'
-- - UUIDs starting with '00000000-', '10000000-', '20000000-', etc.
-- ============================================================================

-- ============================================================================
-- DELETE TEST DATA (in reverse dependency order)
-- ============================================================================

-- Audit Logs (test data only)
DELETE FROM audit_logs
WHERE organization_id IN (
  SELECT id FROM organizations WHERE slug LIKE 'test-%'
);

-- Incoming Leads
DELETE FROM incoming_leads
WHERE id::text LIKE 'A0000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Aftercare Instructions
DELETE FROM aftercare_instructions
WHERE id::text LIKE '95000000-%'
   OR encounter_id IN (
     SELECT id FROM encounters WHERE id::text LIKE '30000000-%'
   );

-- Aftercare Templates
DELETE FROM aftercare_templates
WHERE id::text LIKE '90000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Chart Advisories
DELETE FROM chart_advisories
WHERE id::text LIKE '80000000-%'
   OR person_id IN (
     SELECT id FROM persons WHERE id::text LIKE '20000000-%'
   );

-- Referrals
DELETE FROM referrals
WHERE id::text LIKE '70000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Follow-up Tasks
DELETE FROM follow_up_tasks
WHERE id::text LIKE '60000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Photo Consent Log
DELETE FROM photo_consent_log
WHERE photo_id IN (
  SELECT id FROM photos WHERE id::text LIKE '50000000-%'
);

-- Photos
DELETE FROM photos
WHERE id::text LIKE '50000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Social Assessments
DELETE FROM social_assessments
WHERE encounter_id IN (
  SELECT id FROM encounters WHERE id::text LIKE '30000000-%'
);

-- Wounds
DELETE FROM wounds
WHERE id::text LIKE '40000000-%'
   OR person_id IN (
     SELECT id FROM persons WHERE id::text LIKE '20000000-%'
   );

-- Vital Signs
DELETE FROM vital_signs
WHERE encounter_id IN (
  SELECT id FROM encounters WHERE id::text LIKE '30000000-%'
);

-- Encounters
DELETE FROM encounters
WHERE id::text LIKE '30000000-%'
   OR organization_id::text LIKE '00000000-%';

-- Identifier Aliases
DELETE FROM identifier_aliases
WHERE person_id IN (
  SELECT id FROM persons WHERE id::text LIKE '20000000-%'
);

-- Persons (Patients)
DELETE FROM persons
WHERE id::text LIKE '20000000-%'
   OR organization_id::text LIKE '00000000-%'
   OR given_name LIKE 'TEST-%'
   OR family_name LIKE 'TEST-%'
   OR preferred_name LIKE 'TEST-%';

-- Users
DELETE FROM users
WHERE id::text LIKE '10000000-%'
   OR email LIKE '%@test.oenene.app'
   OR organization_id::text LIKE '00000000-%';

-- Organizations
DELETE FROM organizations
WHERE id::text LIKE '00000000-%'
   OR slug LIKE 'test-%'
   OR name LIKE 'TEST -%';

-- Sync Queue (test data)
DELETE FROM sync_queue
WHERE device_id LIKE 'test-device-%'
   OR user_id::text LIKE '10000000-%';

-- Conflict Resolutions (test data)
DELETE FROM conflict_resolutions
WHERE resolved_by IN (
  SELECT id FROM users WHERE email LIKE '%@test.oenene.app'
);

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================
-- Run these to verify all test data was removed:

-- SELECT COUNT(*) FROM organizations WHERE slug LIKE 'test-%';
-- Expected: 0

-- SELECT COUNT(*) FROM users WHERE email LIKE '%@test.oenene.app';
-- Expected: 0

-- SELECT COUNT(*) FROM persons WHERE given_name LIKE 'TEST-%' OR family_name LIKE 'TEST-%';
-- Expected: 0

-- SELECT COUNT(*) FROM encounters WHERE id::text LIKE '30000000-%';
-- Expected: 0

-- ============================================================================
-- SUMMARY
-- ============================================================================

-- This cleanup script removes:
-- ✓ All test organizations (slug: test-*)
-- ✓ All test users (@test.oenene.app)
-- ✓ All test patients (TEST- prefix or zero-UUID)
-- ✓ All encounters created in test data
-- ✓ All wounds, vital signs, social assessments
-- ✓ All test photos and consent logs
-- ✓ All test follow-ups, referrals, advisories
-- ✓ All test aftercare templates and instructions
-- ✓ All test incoming leads
-- ✓ All test audit logs
-- ✓ All test sync queue entries

-- The script is safe to run multiple times (idempotent)
-- It only deletes data matching specific test patterns

-- ============================================================================
-- NOTES
-- ============================================================================
-- If you need to keep some test data but remove the rest,
-- comment out specific DELETE statements above.
--
-- Always backup your database before running cleanup scripts in production!
