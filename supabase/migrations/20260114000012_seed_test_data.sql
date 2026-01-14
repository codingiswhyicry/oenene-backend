-- Migration: Seed Test Data
-- Description: Creates mock data for testing - ALL DATA MARKED AS TEST
-- Created: 2026-01-14
-- WARNING: This is TEST DATA ONLY - Use cleanup script to remove

-- ============================================================================
-- TEST ORGANIZATIONS
-- ============================================================================

INSERT INTO organizations (id, name, slug, settings, is_active) VALUES
  ('00000000-0000-0000-0000-000000000001', 'TEST - Whatcom Street Medicine', 'test-whatcom-street-med',
    '{"features": {"photo_capture": true, "wound_tracking": true, "social_assessments": true}, "info": {"organization_name": "TEST ORGANIZATION - Whatcom Street Medicine"}}'::jsonb,
    true),
  ('00000000-0000-0000-0000-000000000002', 'TEST - Seattle Street Medicine', 'test-seattle-street-med',
    '{"features": {"photo_capture": true, "wound_tracking": true, "social_assessments": false}, "info": {"organization_name": "TEST ORGANIZATION - Seattle Street Medicine"}}'::jsonb,
    true);

-- ============================================================================
-- TEST USERS
-- ============================================================================
-- Note: These require corresponding auth.users entries in Supabase Auth
-- In production, these would be created via Supabase Auth signup

-- We'll create user entries that reference hypothetical auth IDs
-- In real testing, you'd need to create these via Supabase Auth first

INSERT INTO users (id, organization_id, email, full_name, role, registered_device_ids, is_active) VALUES
  -- Whatcom Street Medicine Staff
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    'test.provider1@test.oenene.app', 'TEST - Dr. Sarah Johnson', 'provider',
    ARRAY['test-device-001', 'test-device-002'], true),
  ('10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    'test.socialworker1@test.oenene.app', 'TEST - Mike Chen', 'social_worker',
    ARRAY['test-device-003'], true),
  ('10000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    'test.admin1@test.oenene.app', 'TEST - Admin User', 'admin',
    ARRAY['test-device-004'], true),

  -- Seattle Street Medicine Staff
  ('10000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000002',
    'test.provider2@test.oenene.app', 'TEST - Nurse Emily Rodriguez', 'provider',
    ARRAY['test-device-005'], true);

-- ============================================================================
-- TEST PERSONS (Patients)
-- ============================================================================

-- Patient 1: Known identity with full information
INSERT INTO persons (id, organization_id, given_name, family_name, preferred_name, date_of_birth,
  approximate_age, gender, pronouns, phone_number, insurance_status, insurance_id,
  allergies, current_medications, chronic_conditions, physical_description, common_locations,
  is_anonymous, created_by) VALUES
  ('20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    'John', 'TEST-Doe', 'Johnny', '1985-03-15', NULL, 'male', 'he/him', '555-0101',
    'medicaid', 'MC123456789',
    ARRAY['Penicillin', 'Sulfa drugs'],
    ARRAY['Metformin 500mg BID', 'Lisinopril 10mg daily'],
    ARRAY['Type 2 Diabetes', 'Hypertension', 'PTSD'],
    'Tall, grey beard, usually wears a red jacket',
    ARRAY['Under 5th Street Bridge', 'Downtown Library'],
    false, '10000000-0000-0000-0000-000000000001');

-- Patient 2: Anonymous patient (minimal information)
INSERT INTO persons (id, organization_id, given_name, family_name, preferred_name, date_of_birth,
  approximate_age, gender, pronouns, physical_description, common_locations,
  is_anonymous, created_by) VALUES
  ('20000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    NULL, NULL, 'TEST-RedBeanie', NULL, 45, 'female', 'she/her',
    'Medium height, red beanie, often has small dog',
    ARRAY['Railroad Park', 'Near old warehouse district'],
    true, '10000000-0000-0000-0000-000000000001');

-- Patient 3: Pseudonymous with surgical history
INSERT INTO persons (id, organization_id, given_name, family_name, preferred_name, date_of_birth,
  approximate_age, gender, pronouns, insurance_status, surgical_history, chronic_conditions,
  physical_description, common_locations, is_anonymous, created_by) VALUES
  ('20000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    'Michael', 'TEST-Smith', 'Mike', '1978-07-22', NULL, 'male', 'he/him', 'medicare',
    ARRAY['Appendectomy 2015', 'Left leg amputation below knee 2020'],
    ARRAY['Chronic pain', 'Diabetes'],
    'Uses wheelchair, left leg amputation, grey hair',
    ARRAY['Central Square', 'Community Kitchen on Main St'],
    false, '10000000-0000-0000-0000-000000000001');

-- Patient 4: Young patient with housing
INSERT INTO persons (id, organization_id, given_name, family_name, preferred_name, date_of_birth,
  approximate_age, gender, pronouns, phone_number, email, insurance_status,
  current_medications, chronic_conditions, is_anonymous, created_by) VALUES
  ('20000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000001',
    'TEST-Maria', 'Garcia', 'Maria', '1995-11-08', NULL, 'female', 'she/her',
    '555-0102', 'test.maria@test.example.com', 'uninsured',
    ARRAY['Sertraline 50mg daily'],
    ARRAY['Anxiety', 'Depression'],
    false, '10000000-0000-0000-0000-000000000001');

-- Patient 5: For Seattle org
INSERT INTO persons (id, organization_id, given_name, family_name, preferred_name, date_of_birth,
  approximate_age, gender, pronouns, physical_description, common_locations,
  is_anonymous, created_by) VALUES
  ('20000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000002',
    'TEST-Alex', 'Johnson', 'Alex', '1990-05-12', NULL, 'non_binary', 'they/them',
    'Short hair, blue jacket, tattoo on left arm',
    ARRAY['Pike Place area', 'Pioneer Square'],
    false, '10000000-0000-0000-0000-000000000004');

-- ============================================================================
-- TEST IDENTIFIER ALIASES
-- ============================================================================

INSERT INTO identifier_aliases (person_id, alias_type, alias_value, notes, created_by) VALUES
  ('20000000-0000-0000-0000-000000000001', 'nickname', 'TEST-Big John', 'Known by outreach team', '10000000-0000-0000-0000-000000000001'),
  ('20000000-0000-0000-0000-000000000001', 'spelling_variant', 'TEST-Jon Doe', 'Spelling used in ER records', '10000000-0000-0000-0000-000000000001'),
  ('20000000-0000-0000-0000-000000000002', 'previous_name', 'TEST-RedHat', 'Changed beanie color in fall', '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST ENCOUNTERS
-- ============================================================================

-- Encounter 1: Routine check with wound
INSERT INTO encounters (id, organization_id, person_id, provider_id, encounter_date, encounter_time,
  location_description, chief_complaint, severity, symptoms, subjective_notes, objective_notes,
  assessment, plan, follow_up_needed, follow_up_notes, is_draft, created_by) VALUES
  ('30000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001',
    '2026-01-10', '14:30:00', 'Under 5th Street Bridge',
    'Infected wound on right foot', 'moderate',
    ARRAY['Pain', 'Swelling', 'Redness'],
    'Patient reports foot pain for 3 days, difficulty walking. Pain 7/10.',
    'Right foot medial aspect - 3cm laceration with purulent drainage, surrounding erythema extending 2cm. Patient afebrile, alert and oriented.',
    'Infected laceration, likely cellulitis. Appears to need oral antibiotics.',
    'Clean wound, apply antibiotic ointment, dress with gauze. Prescribed Keflex 500mg QID x 7 days. Follow up in 3 days.',
    true, 'Check wound healing in 3 days', false, '10000000-0000-0000-0000-000000000001');

-- Encounter 2: Vital signs check
INSERT INTO encounters (id, organization_id, person_id, provider_id, encounter_date, encounter_time,
  location_description, chief_complaint, severity, symptoms, subjective_notes, objective_notes,
  assessment, plan, follow_up_needed, follow_up_notes, is_draft, created_by) VALUES
  ('30000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000001',
    '2026-01-12', '10:15:00', 'Central Square near bus stop',
    'Chronic pain management check', 'routine',
    ARRAY['Pain', 'Fatigue'],
    'Patient reports pain level manageable today. Medications working well.',
    'Patient in wheelchair, appears comfortable. Good spirits. Stump site healing well.',
    'Chronic pain stable. Stump healing without complications.',
    'Continue current medication regimen. Encouraged to visit pain clinic next week.',
    true, 'Pain clinic referral follow-up', false, '10000000-0000-0000-0000-000000000001');

-- Encounter 3: Social assessment focused
INSERT INTO encounters (id, organization_id, person_id, provider_id, encounter_date, encounter_time,
  location_description, chief_complaint, severity, symptoms, subjective_notes, objective_notes,
  assessment, plan, follow_up_needed, follow_up_notes, is_draft, created_by) VALUES
  ('30000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000002',
    '2026-01-13', '11:00:00', 'Community Kitchen on Main St',
    'Needs help with housing application', 'routine',
    ARRAY['Anxiety'],
    'Patient anxious about housing application deadline. Has all documents.',
    'Patient brought birth certificate and social security card. Ready to apply.',
    'Patient prepared for housing application. Anxiety related to process.',
    'Assist with housing application. Connect with case manager at housing authority.',
    true, 'Follow up on housing application status', false, '10000000-0000-0000-0000-000000000002');

-- Encounter 4: Anonymous patient first contact
INSERT INTO encounters (id, organization_id, person_id, provider_id, encounter_date, encounter_time,
  location_description, chief_complaint, severity, symptoms, subjective_notes, objective_notes,
  assessment, plan, follow_up_needed, follow_up_notes, is_draft, created_by) VALUES
  ('30000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001',
    '2026-01-14', '09:30:00', 'Railroad Park near playground',
    'Cough and cold symptoms', 'routine',
    ARRAY['Cough', 'Congestion', 'Fatigue'],
    'Patient reports cough x 5 days, no fever. Sleeping outside in cold.',
    'Productive cough, no respiratory distress. Lungs clear. No fever.',
    'Upper respiratory infection, likely viral.',
    'Provided cough drops, vitamin C. Encouraged to seek shelter. Given info for warming center.',
    true, 'Check back in 1 week if symptoms persist', false, '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST VITAL SIGNS
-- ============================================================================

INSERT INTO vital_signs (encounter_id, blood_pressure_systolic, blood_pressure_diastolic,
  heart_rate, respiratory_rate, temperature_f, oxygen_saturation, pain_scale, blood_glucose) VALUES
  ('30000000-0000-0000-0000-000000000001', 135, 82, 88, 16, 98.8, 97, 7, NULL),
  ('30000000-0000-0000-0000-000000000002', 142, 88, 76, 14, 98.2, 98, 4, 145),
  ('30000000-0000-0000-0000-000000000004', 118, 75, 82, 18, 98.6, 99, 2, NULL);

-- ============================================================================
-- TEST WOUNDS
-- ============================================================================

INSERT INTO wounds (id, person_id, encounter_id, wound_type, body_location, size_cm,
  description, severity, signs_of_infection, requires_specialist, treatment_provided,
  is_healed, is_major_problem) VALUES
  ('40000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001', 'laceration', 'right_foot', 3.0,
    'Medial aspect right foot, purulent drainage, surrounding erythema', 'moderate',
    true, false, 'Cleaned with saline, applied bacitracin, dressed with gauze',
    false, true),
  ('40000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000003',
    '30000000-0000-0000-0000-000000000002', 'surgical', 'left_leg', 12.0,
    'Below knee amputation stump, well-healed surgical site', 'minor',
    false, false, 'Inspection only, site healing well',
    false, false);

-- ============================================================================
-- TEST SOCIAL ASSESSMENTS
-- ============================================================================

INSERT INTO social_assessments (encounter_id, housing_status, housing_needs,
  food_insecurity, needs_clothing, needs_hygiene_supplies, has_id,
  needs_birth_certificate, needs_social_security_card, receiving_snap,
  receiving_ssi_ssdi, needs_benefits_enrollment, mental_health_concerns,
  substance_use_notes, transportation_needs, legal_needs, employment_needs, notes) VALUES
  ('30000000-0000-0000-0000-000000000001', 'unsheltered',
    'Needs shelter referral, winter weather approaching',
    true, true, true, false, true, false, false, false, true,
    'History of PTSD, declined mental health referral today',
    'Reports occasional alcohol use, not interested in treatment at this time',
    'Bus pass needed for medical appointments', 'None reported', 'Not currently seeking',
    'Patient priorities: shelter, food, medical care'),
  ('30000000-0000-0000-0000-000000000003', 'housed_stable',
    NULL, false, false, false, true, false, false, true, true, false,
    'Anxiety about housing stability and paperwork', NULL,
    'Has mobility assistance needed', 'None', 'Interested in job training',
    'Patient stable in housing but anxious about maintaining it'),
  ('30000000-0000-0000-0000-000000000004', 'unsheltered',
    'Immediate shelter needed - winter storm expected',
    true, true, true, false, false, false, false, false, true,
    NULL, NULL, 'None - patient walks with dog', 'None', 'None',
    'Patient declined shelter due to no pet-friendly options available');

-- ============================================================================
-- TEST PHOTOS
-- ============================================================================

INSERT INTO photos (id, organization_id, person_id, encounter_id, wound_id,
  storage_path, file_name, file_size_bytes, mime_type, photo_type, description,
  consent_obtained, consent_obtained_at, consent_obtained_by, consent_method,
  thumbnail_storage_path, created_by) VALUES
  ('50000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
    '40000000-0000-0000-0000-000000000001',
    'test/photos/wound_001.jpg', 'TEST_wound_right_foot_20260110.jpg', 245678, 'image/jpeg',
    'wound', 'Right foot laceration - day 1',
    true, '2026-01-10 14:35:00', '10000000-0000-0000-0000-000000000001', 'verbal',
    'test/photos/thumb_wound_001.jpg', '10000000-0000-0000-0000-000000000001'),
  ('50000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000002',
    '40000000-0000-0000-0000-000000000002',
    'test/photos/wound_002.jpg', 'TEST_stump_check_20260112.jpg', 189234, 'image/jpeg',
    'wound', 'Amputation stump healing check',
    true, '2026-01-12 10:20:00', '10000000-0000-0000-0000-000000000001', 'verbal',
    'test/photos/thumb_wound_002.jpg', '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST PHOTO CONSENT LOG
-- ============================================================================
-- Note: Some entries auto-created by trigger, these are manual historical entries

INSERT INTO photo_consent_log (photo_id, person_id, consent_action, consent_method,
  notes, recorded_by, recorded_at) VALUES
  ('50000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
    'granted', 'verbal', 'Patient verbally agreed to wound photo for medical tracking',
    '10000000-0000-0000-0000-000000000001', '2026-01-10 14:35:00'),
  ('50000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000003',
    'granted', 'verbal', 'Patient consented to surgical site photo',
    '10000000-0000-0000-0000-000000000001', '2026-01-12 10:20:00');

-- ============================================================================
-- TEST FOLLOW-UP TASKS
-- ============================================================================

INSERT INTO follow_up_tasks (id, organization_id, person_id, encounter_id, task_type,
  priority, title, description, due_date, due_in_days, assigned_to, assigned_to_team,
  status, attempts, created_by) VALUES
  ('60000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
    'wound_check', 'high', 'Check infected foot wound',
    'Follow up on right foot laceration - should be improving with antibiotics',
    '2026-01-13', NULL, '10000000-0000-0000-0000-000000000001', 'clinical',
    'pending', 0, '10000000-0000-0000-0000-000000000001'),
  ('60000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000002',
    'medication_check', 'medium', 'Pain clinic follow-up',
    'Ensure patient made it to pain clinic appointment',
    '2026-01-19', NULL, '10000000-0000-0000-0000-000000000001', 'clinical',
    'pending', 0, '10000000-0000-0000-0000-000000000001'),
  ('60000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000004', '30000000-0000-0000-0000-000000000003',
    'social_work', 'urgent', 'Housing application follow-up',
    'Check status of housing application submitted on 1/13',
    '2026-01-20', NULL, '10000000-0000-0000-0000-000000000002', 'social_work',
    'pending', 0, '10000000-0000-0000-0000-000000000002'),
  ('60000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000004',
    'locate_patient', 'low', 'Check on patient with URI',
    'Try to find RedBeanie at usual locations to check if symptoms improved',
    '2026-01-21', NULL, NULL, 'general',
    'pending', 0, '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST REFERRALS
-- ============================================================================

INSERT INTO referrals (id, organization_id, person_id, encounter_id, referral_type,
  referral_to, referral_reason, contact_name, contact_phone, contact_email,
  urgency, status, status_notes, assigned_to, created_by) VALUES
  ('70000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
    'clinical', 'TEST - Downtown Medical Clinic', 'Infected wound requiring follow-up care',
    'Dr. Test Williams', '555-0201', 'test.clinic@test.example.com',
    'urgent', 'pending', 'Called and left message on 1/11',
    '10000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001'),
  ('70000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000004', '30000000-0000-0000-0000-000000000003',
    'housing', 'TEST - Housing Authority', 'Emergency housing application',
    'Jane Test', '555-0202', 'test.housing@test.example.com',
    'urgent', 'appointment_scheduled', 'Appointment set for 1/18 at 2pm',
    '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000002'),
  ('70000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000004',
    'social', 'TEST - Warming Center', 'Emergency shelter for winter storm',
    'TEST Shelter Coordinator', '555-0203', 'test.shelter@test.example.com',
    'urgent', 'declined', 'Patient declined - no pet-friendly shelter available',
    '10000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST CHART ADVISORIES
-- ============================================================================

INSERT INTO chart_advisories (id, person_id, advisory_type, severity, title, content,
  is_active, expires_at, created_by) VALUES
  ('80000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
    'substance_use', 'medium', 'Alcohol use - occasional',
    'Patient reports occasional alcohol use. Not interested in treatment currently. Approach topic gently.',
    true, NULL, '10000000-0000-0000-0000-000000000001'),
  ('80000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001',
    'medication_sensitivity', 'high', 'Allergies: Penicillin, Sulfa',
    'SEVERE ALLERGIES: Penicillin causes anaphylaxis, Sulfa causes severe rash. Use alternative antibiotics.',
    true, NULL, '10000000-0000-0000-0000-000000000001'),
  ('80000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000004',
    'behavioral', 'low', 'Anxiety with paperwork',
    'Patient becomes very anxious with forms and official processes. Provide extra support and patience.',
    true, NULL, '10000000-0000-0000-0000-000000000002'),
  ('80000000-0000-0000-0000-000000000004', '20000000-0000-0000-0000-000000000002',
    'safety', 'medium', 'Has protective dog',
    'Patient has small dog that is protective. Announce presence before approaching. Dog is patient''s only companion.',
    true, NULL, '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST AFTERCARE TEMPLATES
-- ============================================================================

INSERT INTO aftercare_templates (id, organization_id, name, category, content,
  use_count, is_active, created_by) VALUES
  ('90000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    'TEST - Wound Care - Basic Laceration', 'wound_care',
    '# Wound Care Instructions (TEST)

## Cleaning
- Wash wound gently with soap and water daily
- Pat dry with clean towel

## Dressing
- Apply antibiotic ointment (provided)
- Cover with clean bandage
- Change bandage daily or if it gets wet/dirty

## Warning Signs - Seek Help If:
- Increasing pain, redness, or swelling
- Red streaks from wound
- Pus or bad smell
- Fever over 100.4°F

## Follow-up
Come back in 3 days or sooner if problems.

**TEST DATA - For demonstration only**',
    5, true, '10000000-0000-0000-0000-000000000001'),
  ('90000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    'TEST - Cold & Flu Care', 'general',
    '# Cold & Flu Care (TEST)

## Rest
- Get plenty of rest
- Stay warm and dry if possible

## Fluids
- Drink lots of water, tea, or soup
- Avoid alcohol and caffeine

## Symptoms
- Use cough drops (provided)
- Take Tylenol/ibuprofen for aches (if you have it)

## Seek Help If:
- Fever over 101°F for more than 3 days
- Trouble breathing
- Chest pain
- Coughing up blood

**TEST DATA - For demonstration only**',
    2, true, '10000000-0000-0000-0000-000000000001'),
  ('90000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    'TEST - Diabetes Management', 'medication',
    '# Diabetes Management Tips (TEST)

## Medications
- Take medications as prescribed
- Don''t skip doses even if you feel fine

## Diet
- Try to eat regular meals
- Limit sugar and processed foods when possible
- Eat fruits and vegetables

## Warning Signs
- Very thirsty or urinating a lot
- Shaking, sweating, confusion (low sugar)
- Very high blood sugar over 300

## Follow-up
Check blood sugar regularly if you have testing supplies.

**TEST DATA - For demonstration only**',
    1, true, '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST AFTERCARE INSTRUCTIONS
-- ============================================================================

INSERT INTO aftercare_instructions (id, encounter_id, template_id, content,
  delivery_method, delivered_at, created_by) VALUES
  ('95000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
    '90000000-0000-0000-0000-000000000001',
    '# Wound Care Instructions (TEST) - Customized for John

## Your Antibiotic
Take Keflex 500mg FOUR TIMES daily for 7 days. Don''t stop early even if feeling better.

## Cleaning
- Wash wound gently with soap and water daily
- Pat dry with clean towel

## Dressing
- Apply antibiotic ointment (provided)
- Cover with clean bandage
- Change bandage daily or if it gets wet/dirty

## Warning Signs - Seek Help If:
- Increasing pain, redness, or swelling
- Red streaks from wound
- Pus or bad smell
- Fever over 100.4°F

## Follow-up
Come back in 3 days (around January 13th) or sooner if problems.

**TEST DATA**',
    'printed', '2026-01-10 14:45:00', '10000000-0000-0000-0000-000000000001'),
  ('95000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000004',
    '90000000-0000-0000-0000-000000000002',
    '# Cold & Flu Care (TEST)

## Rest
- Get plenty of rest
- Warming center info: Call 555-0203 for bed availability
- Stay warm and dry if possible

## Fluids
- Drink lots of water, tea, or soup
- Community kitchen has hot soup daily

## Symptoms
- Use cough drops (provided - full bag)
- Vitamin C packets (provided)

## Seek Help If:
- Fever over 101°F for more than 3 days
- Trouble breathing
- Chest pain

Check back in one week if not better.

**TEST DATA**',
    'verbal_only', NULL, '10000000-0000-0000-0000-000000000001');

-- ============================================================================
-- TEST INCOMING LEADS
-- ============================================================================

INSERT INTO incoming_leads (id, organization_id, person_id, source, source_contact,
  subject, content, attachment_urls, status, assigned_to, received_at, created_by) VALUES
  ('A0000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001', 'email', 'test.nurse@test.hospital.com',
    'TEST - Patient John Doe discharged from ER',
    'Patient John TEST-Doe was seen in our ER on 1/9 for foot infection. He was given antibiotics and discharged. He mentioned he sees your street medicine team. Please follow up on wound care. He needs to keep taking antibiotics for full 7 days.

Discharge summary attached.

This is TEST DATA.',
    ARRAY['test/attachments/discharge_summary_001.pdf'],
    'acted_on', '10000000-0000-0000-0000-000000000001',
    '2026-01-10 08:30:00', '10000000-0000-0000-0000-000000000003'),
  ('A0000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001',
    NULL, 'community_member', 'TEST - Concerned Citizen',
    'TEST - Person sleeping in dangerous area',
    'There is someone (woman with red beanie and small dog) sleeping behind the abandoned warehouse on Railroad St. It''s not safe there, especially with the cold weather coming. Can someone from your team check on her?

This is TEST DATA.',
    NULL, 'new', NULL, '2026-01-13 16:45:00', '10000000-0000-0000-0000-000000000003'),
  ('A0000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000003', 'partner_agency', 'TEST - Pain Clinic',
    'TEST - Patient Mike Smith appointment scheduled',
    'Patient Mike TEST-Smith has appointment scheduled for pain management consultation on January 19th at 2pm. Please remind him if you see him. He should bring his current medications list.

This is TEST DATA.',
    NULL, 'new', '10000000-0000-0000-0000-000000000001',
    '2026-01-14 10:00:00', '10000000-0000-0000-0000-000000000003');

-- ============================================================================
-- TEST AUDIT LOGS
-- ============================================================================

INSERT INTO audit_logs (organization_id, user_id, user_email, action_type, resource_type,
  resource_id, details, ip_address) VALUES
  ('00000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001',
    'test.provider1@test.oenene.app', 'create_encounter', 'encounter',
    '30000000-0000-0000-0000-000000000001',
    '{"patient_name": "TEST-John Doe", "severity": "moderate", "test_data": true}'::jsonb,
    '127.0.0.1'),
  ('00000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001',
    'test.provider1@test.oenene.app', 'view_chart', 'person',
    '20000000-0000-0000-0000-000000000001',
    '{"action": "viewed patient chart", "test_data": true}'::jsonb,
    '127.0.0.1'),
  ('00000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001',
    'test.provider1@test.oenene.app', 'capture_photo', 'photo',
    '50000000-0000-0000-0000-000000000001',
    '{"consent_obtained": true, "photo_type": "wound", "test_data": true}'::jsonb,
    '127.0.0.1');

-- ============================================================================
-- SUMMARY
-- ============================================================================

-- This test data includes:
-- - 2 test organizations
-- - 4 test users (providers, social worker, admin)
-- - 5 test patients (various scenarios: known, anonymous, pseudonymous)
-- - 3 identifier aliases
-- - 4 test encounters
-- - 3 vital signs records
-- - 2 wound records
-- - 3 social assessments
-- - 2 photos with consent
-- - 2 photo consent log entries
-- - 4 follow-up tasks
-- - 3 referrals
-- - 4 chart advisories
-- - 3 aftercare templates
-- - 2 aftercare instructions
-- - 3 incoming leads
-- - 3 audit log entries

-- All data is clearly marked with:
-- - "TEST" in organization names
-- - "TEST-" prefixes in patient names
-- - @test.oenene.app email domain
-- - UUIDs starting with zeros for easy identification
-- - "TEST DATA" notes in content

-- Use the cleanup script (20260114000013_cleanup_test_data.sql) to remove all this data.
