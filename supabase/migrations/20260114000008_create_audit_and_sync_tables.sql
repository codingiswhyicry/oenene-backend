-- Migration: Create Audit Logs, Sync Queue, and Conflict Resolutions Tables
-- Description: HIPAA compliance, offline sync support, and conflict tracking
-- Created: 2026-01-14

-- ============================================================================
-- Audit Logs Table
-- ============================================================================
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Actor
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  user_email VARCHAR(255),

  -- Action
  action_type VARCHAR(100) NOT NULL, -- 'create_person', 'view_chart', 'export_data', 'delete_photo', etc.
  resource_type VARCHAR(50) NOT NULL, -- 'person', 'encounter', 'photo', etc.
  resource_id UUID,

  -- Context
  details JSONB, -- Additional action-specific data
  ip_address INET,
  user_agent TEXT,

  -- Timestamp
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for audit_logs
CREATE INDEX idx_audit_organization ON audit_logs(organization_id);
CREATE INDEX idx_audit_user ON audit_logs(user_id);
CREATE INDEX idx_audit_action ON audit_logs(action_type);
CREATE INDEX idx_audit_resource ON audit_logs(resource_type, resource_id);
CREATE INDEX idx_audit_created ON audit_logs(created_at DESC);

-- ============================================================================
-- Sync Queue Table
-- ============================================================================
CREATE TABLE sync_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- Device info
  device_id VARCHAR(255) NOT NULL,
  user_id UUID NOT NULL REFERENCES users(id),

  -- Sync item
  entity_type VARCHAR(50) NOT NULL, -- 'person', 'encounter', 'photo', etc.
  entity_id UUID NOT NULL,
  local_id VARCHAR(255), -- Device-local identifier

  operation VARCHAR(20) NOT NULL, -- 'create', 'update', 'delete'

  -- Payload
  data JSONB NOT NULL,

  -- Status
  status VARCHAR(20) DEFAULT 'pending', -- 'pending', 'synced', 'conflict', 'error'
  error_message TEXT,
  retry_count INTEGER DEFAULT 0,

  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  synced_at TIMESTAMPTZ,
  last_retry_at TIMESTAMPTZ
);

-- Indexes for sync_queue
CREATE INDEX idx_sync_device ON sync_queue(device_id);
CREATE INDEX idx_sync_user ON sync_queue(user_id);
CREATE INDEX idx_sync_status ON sync_queue(status);
CREATE INDEX idx_sync_created ON sync_queue(created_at);

-- ============================================================================
-- Conflict Resolutions Table
-- ============================================================================
CREATE TABLE conflict_resolutions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  entity_type VARCHAR(50) NOT NULL,
  entity_id UUID NOT NULL,

  -- Conflict details
  server_version JSONB,
  device_version JSONB,
  resolved_version JSONB,

  resolution_method VARCHAR(50), -- 'server_wins', 'device_wins', 'merged', 'manual'
  resolved_by UUID REFERENCES users(id),

  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for conflict_resolutions
CREATE INDEX idx_conflicts_entity ON conflict_resolutions(entity_type, entity_id);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE audit_logs IS 'Immutable audit trail of all sensitive actions for HIPAA compliance';
COMMENT ON TABLE sync_queue IS 'Offline sync tracking for device-to-server synchronization';
COMMENT ON TABLE conflict_resolutions IS 'Tracks how sync conflicts were resolved';
COMMENT ON COLUMN audit_logs.action_type IS 'Type of action performed (create, view, export, delete, etc.)';
COMMENT ON COLUMN audit_logs.details IS 'JSONB field for additional action-specific data';
COMMENT ON COLUMN sync_queue.local_id IS 'Device-local UUID for tracking before server sync';
COMMENT ON COLUMN sync_queue.data IS 'JSONB payload containing the entity data to sync';
COMMENT ON COLUMN conflict_resolutions.resolution_method IS 'How the conflict was resolved (server_wins, device_wins, merged, manual)';
