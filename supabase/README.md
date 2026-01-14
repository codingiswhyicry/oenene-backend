# Oenene Backend - Supabase Schema

This directory contains the Supabase database schema for the **Street Medicine Mobile Application**.

## Overview

The database schema is designed to support:

- **Offline-first architecture** - Full local caching and sync support
- **Privacy-first approach** - No mandatory fields, no GPS tracking, anonymous patient support
- **HIPAA compliance** - Row Level Security (RLS) policies, audit logs, consent tracking
- **Multi-tenancy** - Support for multiple street medicine organizations
- **Flexible identity management** - Support for anonymous, pseudonymous, and known patients

## Migrations

Migrations are numbered sequentially and should be run in order:

### Core Schema

1. **`20260114000001_create_custom_types.sql`**
   - Creates PostgreSQL ENUM types for consistent value constraints
   - Includes: user roles, gender types, insurance status, severity levels, task/referral statuses

2. **`20260114000002_create_organizations_and_users.sql`**
   - Organizations table for multi-tenancy
   - Users table extending Supabase Auth with role-based access

3. **`20260114000003_create_persons_and_aliases.sql`**
   - Persons (patients/clients) with flexible identity support
   - Identifier aliases for handling name variations and spelling inconsistencies
   - Full-text search support

4. **`20260114000004_create_encounters_and_clinical_data.sql`**
   - Encounters (field interactions)
   - Vital signs
   - Wounds with progression tracking
   - Social assessments

5. **`20260114000005_create_photos_and_consent.sql`**
   - Photo storage with strict consent requirements
   - Photo consent log (immutable audit trail)

6. **`20260114000006_create_followups_referrals_advisories.sql`**
   - Follow-up tasks for patient care tracking
   - Referrals to external providers
   - Chart advisories (internal-only sensitive notes)

7. **`20260114000007_create_aftercare_and_leads.sql`**
   - Aftercare instruction templates
   - Aftercare instructions given to patients
   - Incoming leads (external information about patients)

8. **`20260114000008_create_audit_and_sync_tables.sql`**
   - Audit logs for HIPAA compliance
   - Sync queue for offline-first architecture
   - Conflict resolutions for sync conflicts

### Performance & Security

9. **`20260114000009_create_additional_indexes.sql`**
   - Composite indexes for common query patterns
   - Partial indexes for efficiency

10. **`20260114000010_enable_rls_policies.sql`**
    - Comprehensive Row Level Security policies
    - Multi-tenancy enforcement
    - Consent-based photo access
    - Role-based access control

11. **`20260114000011_create_triggers_and_functions.sql`**
    - Automatic `updated_at` timestamp updates
    - Template use count tracking
    - Automatic consent change logging

### Test Data (Optional)

12. **`20260114000012_seed_test_data.sql`** *(Optional)*
    - Comprehensive test/seed data for development
    - 2 test organizations, 4 users, 5 patients
    - Sample encounters, wounds, photos, follow-ups
    - All data clearly marked with TEST identifiers

13. **`20260114000013_cleanup_test_data.sql`** *(Cleanup)*
    - Removes all test data safely
    - Targets only data with test patterns
    - Safe to run multiple times

## Key Entities

### Core Entities

- **organizations** - Multi-tenancy support for different street medicine programs
- **users** - Provider accounts (extends Supabase Auth)
- **persons** - Patient/client records with flexible identity
- **encounters** - Field interactions or clinic visits
- **wounds** - Wound tracking with progression monitoring
- **photos** - Photo attachments with strict consent tracking

### Supporting Entities

- **identifier_aliases** - Alternative names/identifiers for patients
- **vital_signs** - Optional vitals captured during encounters
- **social_assessments** - Social needs and resource requirements
- **follow_up_tasks** - Task tracking for patient care
- **referrals** - Clinical and social referrals
- **chart_advisories** - Internal-only sensitive notes
- **aftercare_templates** - Reusable aftercare instructions
- **aftercare_instructions** - Instructions given to patients
- **incoming_leads** - External information about patients

### System Entities

- **audit_logs** - Immutable audit trail for HIPAA compliance
- **sync_queue** - Offline sync tracking
- **conflict_resolutions** - Sync conflict resolution tracking
- **photo_consent_log** - Photo consent audit trail

## Security Model

### Row Level Security (RLS)

All tables have RLS enabled with policies that enforce:

1. **Multi-tenancy** - Users can only access data from their organization
2. **Role-based access** - Admins have additional privileges
3. **Consent requirements** - Photos require explicit consent to view
4. **Audit trail** - All sensitive actions are logged

### Key RLS Policies

- Users access only their organization's data
- Photos require `consent_obtained = true` to view
- Only admins can manage users and view audit logs
- Chart advisories are internal-only (provider access only)

## Offline Sync Strategy

The schema supports offline-first architecture with:

1. **Local storage** - `local_id` fields for device-local tracking
2. **Sync queue** - Tracks pending sync operations
3. **Conflict resolution** - Logs how conflicts were resolved
4. **Timestamp tracking** - `synced_at` fields for sync status

### Conflict Resolution Rules

1. **Last-Write-Wins** - Default for most entities (compare `updated_at`)
2. **Additive Merge** - For arrays (medications, allergies, symptoms)
3. **Manual Resolution** - For photos and sensitive data

## Running Migrations

### Using Supabase CLI

```bash
# Link your project
supabase link --project-ref your-project-ref

# Run all migrations
supabase db push

# Or run specific migration
supabase db push --file supabase/migrations/20260114000001_create_custom_types.sql
```

### Using Supabase Dashboard

1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Copy and paste each migration file in order
4. Execute each migration

## Test Data

### Loading Test Data

The repository includes comprehensive test/seed data for development and testing.

**Migration 12**: `20260114000012_seed_test_data.sql`

This creates realistic test data including:
- 2 test organizations (Whatcom and Seattle Street Medicine)
- 4 test users (providers, social worker, admin)
- 5 test patients (various scenarios: known, anonymous, pseudonymous)
- 4 test encounters with clinical data
- Wounds, vital signs, and social assessments
- Photos with consent tracking
- Follow-up tasks, referrals, and chart advisories
- Aftercare templates and instructions
- Incoming leads from external sources
- Audit log entries

### Test Data Identifiers

All test data is clearly marked for easy identification:

| Pattern | Description | Example |
|---------|-------------|---------|
| **Organization slugs** | Prefixed with `test-` | `test-whatcom-street-med` |
| **User emails** | Domain `@test.oenene.app` | `test.provider1@test.oenene.app` |
| **UUIDs** | Start with zeros by segment | `00000000-...`, `10000000-...`, etc. |
| **Names** | Prefixed with `TEST-` | `TEST-Doe`, `TEST-RedBeanie` |
| **Content** | Contains "TEST DATA" notes | Various fields marked |

### Loading Test Data

```bash
# Using Supabase CLI
supabase db push --file supabase/migrations/20260114000012_seed_test_data.sql

# Or via Dashboard SQL Editor
# Copy and paste the contents of 20260114000012_seed_test_data.sql
```

**Note**: You'll need to create corresponding Supabase Auth users for the test user accounts. The migration creates user records that reference hypothetical auth IDs. In a real testing environment, create these via:

```javascript
// Example: Create test auth user
const { data, error } = await supabase.auth.signUp({
  email: 'test.provider1@test.oenene.app',
  password: 'test-password-123',
  options: {
    data: {
      full_name: 'TEST - Dr. Sarah Johnson',
      organization_id: '00000000-0000-0000-0000-000000000001'
    }
  }
})
```

### Removing Test Data

**Migration 13**: `20260114000013_cleanup_test_data.sql`

This cleanup script safely removes ALL test data by targeting:
- Organizations with `test-` prefix
- Users with `@test.oenene.app` emails
- All UUIDs starting with zeros
- All names with `TEST-` prefix

```bash
# WARNING: This permanently deletes all test data!

# Using Supabase CLI
supabase db push --file supabase/migrations/20260114000013_cleanup_test_data.sql

# Or via Dashboard SQL Editor
# Copy and paste the contents of 20260114000013_cleanup_test_data.sql
```

The cleanup script is:
- ✅ **Safe**: Only targets data matching specific test patterns
- ✅ **Idempotent**: Can be run multiple times safely
- ✅ **Comprehensive**: Removes all test data in correct dependency order
- ✅ **Non-destructive**: Won't affect production data

### Verification After Cleanup

Run these queries to verify test data removal:

```sql
-- Should return 0
SELECT COUNT(*) FROM organizations WHERE slug LIKE 'test-%';
SELECT COUNT(*) FROM users WHERE email LIKE '%@test.oenene.app';
SELECT COUNT(*) FROM persons WHERE given_name LIKE 'TEST-%';
```

## Data Model Diagram

```
Organizations
    ↓ (1:N)
Users → Persons → Encounters → [Wounds, Vital Signs, Social Assessments]
                      ↓
                  Photos (consent-gated)
                      ↓
              Photo Consent Log

Persons → [Follow-Up Tasks, Referrals, Chart Advisories, Identifier Aliases]
```

## Privacy & Compliance

### HIPAA Compliance Features

- ✅ Row Level Security (RLS) on all tables
- ✅ Audit logging for all sensitive operations
- ✅ Encryption at rest (Supabase default)
- ✅ Consent tracking for photos
- ✅ No GPS or location tracking
- ✅ Support for anonymous patients

### Privacy Design Principles

- **No mandatory fields** - Support fully anonymous patients
- **No GPS tracking** - Location is user-entered text only
- **Consent-first** - Photos require explicit consent
- **Internal notes** - Chart advisories never shown to patients
- **Flexible identity** - Support for pseudonymous and partial identities

## Development

### Adding New Migrations

When creating new migrations:

1. Use timestamp-based naming: `YYYYMMDDHHMMSS_description.sql`
2. Include descriptive comments
3. Update this README with the migration details
4. Test migrations on a development database first

### Best Practices

- Always enable RLS on new tables
- Add appropriate indexes for foreign keys and common queries
- Document sensitive fields with comments
- Use ENUM types for consistent value constraints
- Add audit logging for sensitive operations

## Troubleshooting

### Common Issues

**Issue**: Migration fails due to missing dependencies
**Solution**: Ensure migrations are run in sequential order

**Issue**: RLS policies blocking legitimate access
**Solution**: Check that user is properly authenticated and belongs to correct organization

**Issue**: Photos not visible despite consent
**Solution**: Verify `consent_obtained = true` and user has organization access

## Support

For questions or issues:

- Review the PRD and schema documentation
- Check Supabase logs for detailed error messages
- Verify RLS policies are correctly configured
- Ensure migrations were run in correct order

## Version History

- **v1.0** (2026-01-14) - Initial schema implementation
  - All core tables and relationships
  - RLS policies for HIPAA compliance
  - Offline sync support
  - Photo consent tracking

## License

This schema is part of the Oenene Street Medicine Application project.

**Author**: Amanda Southworth & Claude (Oenene Development)

**Last Updated**: January 14, 2026
