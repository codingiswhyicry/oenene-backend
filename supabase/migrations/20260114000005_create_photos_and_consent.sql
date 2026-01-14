-- Migration: Create Photos and Photo Consent Log Tables
-- Description: Photo attachments with strict consent tracking
-- Created: 2026-01-14

-- ============================================================================
-- Photos Table
-- ============================================================================
CREATE TABLE photos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Relationships
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  encounter_id UUID REFERENCES encounters(id) ON DELETE SET NULL,
  wound_id UUID REFERENCES wounds(id) ON DELETE SET NULL,

  -- Storage
  storage_path VARCHAR(500) NOT NULL, -- S3 path
  file_name VARCHAR(255),
  file_size_bytes INTEGER,
  mime_type VARCHAR(50),

  -- Metadata
  photo_type VARCHAR(50), -- 'wound', 'condition', 'id_document', 'other'
  description TEXT,

  -- Consent (critical)
  consent_obtained BOOLEAN NOT NULL DEFAULT false,
  consent_obtained_at TIMESTAMPTZ,
  consent_obtained_by UUID REFERENCES users(id),
  consent_method VARCHAR(50), -- 'verbal', 'written', 'implied'

  -- Thumbnail
  thumbnail_storage_path VARCHAR(500),

  -- Sync
  uploaded_at TIMESTAMPTZ,
  local_id VARCHAR(255),

  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for photos
CREATE INDEX idx_photos_organization ON photos(organization_id);
CREATE INDEX idx_photos_person ON photos(person_id);
CREATE INDEX idx_photos_encounter ON photos(encounter_id);
CREATE INDEX idx_photos_wound ON photos(wound_id);
CREATE INDEX idx_photos_consent ON photos(consent_obtained);
CREATE INDEX idx_photos_uploaded ON photos(uploaded_at);

-- ============================================================================
-- Photo Consent Log Table
-- ============================================================================
CREATE TABLE photo_consent_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  photo_id UUID NOT NULL REFERENCES photos(id) ON DELETE CASCADE,
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,

  consent_action VARCHAR(20) NOT NULL, -- 'granted', 'revoked', 'updated'
  consent_method VARCHAR(50) NOT NULL,

  notes TEXT,

  recorded_by UUID NOT NULL REFERENCES users(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for photo_consent_log
CREATE INDEX idx_consent_log_photo ON photo_consent_log(photo_id);
CREATE INDEX idx_consent_log_person ON photo_consent_log(person_id);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE photos IS 'Photo attachments with strict consent tracking';
COMMENT ON TABLE photo_consent_log IS 'Immutable audit trail for consent events';
COMMENT ON COLUMN photos.consent_obtained IS 'Must be true for photo to be viewable - enforced by RLS policies';
COMMENT ON COLUMN photos.consent_method IS 'How consent was obtained (verbal is most common in street medicine)';
COMMENT ON COLUMN photos.storage_path IS 'S3 or Supabase Storage path to the photo file';
COMMENT ON COLUMN photo_consent_log.consent_action IS 'Action taken: granted, revoked, or updated';
