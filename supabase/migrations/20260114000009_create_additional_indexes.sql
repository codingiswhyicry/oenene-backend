-- Migration: Additional Composite Indexes for Performance
-- Description: Add composite indexes for common query patterns
-- Created: 2026-01-14

-- ============================================================================
-- Composite Indexes for Common Queries
-- ============================================================================

-- Recent encounters by provider
CREATE INDEX idx_encounters_provider_date ON encounters(provider_id, encounter_date DESC);

-- Photos awaiting upload (partial index for efficiency)
CREATE INDEX idx_photos_pending_upload ON photos(uploaded_at) WHERE uploaded_at IS NULL;

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON INDEX idx_encounters_provider_date IS 'Optimizes queries for provider encounter history';
COMMENT ON INDEX idx_photos_pending_upload IS 'Partial index for photos pending upload to server';
