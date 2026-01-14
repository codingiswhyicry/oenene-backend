-- Migration: Create Organizations and Users Tables
-- Description: Multi-tenancy support and user management
-- Created: 2026-01-14

-- ============================================================================
-- Organizations Table
-- ============================================================================
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(100) UNIQUE NOT NULL, -- URL-safe identifier

  -- Configuration
  settings JSONB DEFAULT '{}', -- Program-specific settings

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for organizations
CREATE INDEX idx_organizations_slug ON organizations(slug);
CREATE INDEX idx_organizations_active ON organizations(is_active);

-- ============================================================================
-- Users Table
-- ============================================================================
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Profile
  email VARCHAR(255) NOT NULL UNIQUE,
  full_name VARCHAR(255) NOT NULL,
  role user_role NOT NULL, -- Uses the ENUM we created

  -- Device Management
  registered_device_ids TEXT[], -- Array of device identifiers

  -- Status
  is_active BOOLEAN DEFAULT true,
  last_login_at TIMESTAMPTZ,

  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for users
CREATE INDEX idx_users_organization ON users(organization_id);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE organizations IS 'Multi-tenancy support for different street medicine programs';
COMMENT ON TABLE users IS 'Provider accounts extending Supabase Auth with metadata';
COMMENT ON COLUMN organizations.settings IS 'JSONB field for program-specific configuration (features, info, etc.)';
COMMENT ON COLUMN users.registered_device_ids IS 'Array of device identifiers for offline sync tracking';
