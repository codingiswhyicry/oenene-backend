-- Migration: Create Persons and Identifier Aliases Tables
-- Description: Patient/client records with flexible identity support
-- Created: 2026-01-14

-- ============================================================================
-- Persons Table (Patient Records)
-- ============================================================================
CREATE TABLE persons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Identity (all optional to support anonymous patients)
  given_name VARCHAR(255),
  family_name VARCHAR(255),
  preferred_name VARCHAR(255), -- Nickname or street name
  date_of_birth DATE,
  approximate_age INTEGER, -- Use when DOB unknown

  -- Demographics
  gender gender_type,
  pronouns VARCHAR(50),

  -- Contact (rarely available)
  phone_number VARCHAR(20),
  email VARCHAR(255),
  emergency_contact_name VARCHAR(255),
  emergency_contact_phone VARCHAR(20),

  -- Insurance
  insurance_status insurance_status_type,
  insurance_id VARCHAR(100),

  -- Medical History (stored as arrays for flexibility)
  allergies TEXT[],
  current_medications TEXT[],
  chronic_conditions TEXT[],
  surgical_history TEXT[],

  -- Descriptive identifiers (for searching when name unknown)
  physical_description TEXT, -- "Tall, grey beard, usually wears red jacket"
  common_locations TEXT[], -- ["Under 5th St Bridge", "Downtown library"]

  -- Status flags
  is_anonymous BOOLEAN DEFAULT false,
  is_merged BOOLEAN DEFAULT false, -- If this record was merged into another
  merged_into_person_id UUID REFERENCES persons(id),

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  updated_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for persons
CREATE INDEX idx_persons_organization ON persons(organization_id);
CREATE INDEX idx_persons_given_name ON persons(given_name);
CREATE INDEX idx_persons_family_name ON persons(family_name);
CREATE INDEX idx_persons_preferred_name ON persons(preferred_name);
CREATE INDEX idx_persons_dob ON persons(date_of_birth);
CREATE INDEX idx_persons_created_by ON persons(created_by);
CREATE INDEX idx_persons_anonymous ON persons(is_anonymous);

-- Full-text search on names and descriptions
CREATE INDEX idx_persons_search ON persons USING gin(
  to_tsvector('english',
    COALESCE(given_name, '') || ' ' ||
    COALESCE(family_name, '') || ' ' ||
    COALESCE(preferred_name, '') || ' ' ||
    COALESCE(physical_description, '')
  )
);

-- ============================================================================
-- Identifier Aliases Table
-- ============================================================================
CREATE TABLE identifier_aliases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES persons(id) ON DELETE CASCADE,

  alias_type VARCHAR(50) NOT NULL, -- 'name', 'nickname', 'spelling_variant', 'previous_name'
  alias_value VARCHAR(255) NOT NULL,

  notes TEXT,

  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for identifier_aliases
CREATE INDEX idx_aliases_person ON identifier_aliases(person_id);
CREATE INDEX idx_aliases_value ON identifier_aliases(alias_value);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE persons IS 'Patient/client records - designed for flexibility with anonymous/partial identity';
COMMENT ON TABLE identifier_aliases IS 'Alternative names, spellings, or identifiers for a person';
COMMENT ON COLUMN persons.is_anonymous IS 'True if patient identity is completely unknown or pseudonymous';
COMMENT ON COLUMN persons.physical_description IS 'Free-text description for identifying patients without formal names';
COMMENT ON COLUMN persons.common_locations IS 'Array of locations where patient is typically found';
