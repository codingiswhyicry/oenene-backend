-- Migration: Create Aftercare Templates, Instructions, and Incoming Leads Tables
-- Description: Aftercare instruction management and external information ingestion
-- Created: 2026-01-14

-- ============================================================================
-- Aftercare Templates Table
-- ============================================================================
CREATE TABLE aftercare_templates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Template details
  name VARCHAR(255) NOT NULL,
  category VARCHAR(100), -- 'wound_care', 'post_op', 'medication', 'general'

  content TEXT NOT NULL, -- Markdown or plain text

  -- Usage tracking
  use_count INTEGER DEFAULT 0,
  last_used_at TIMESTAMPTZ,

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Metadata
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for aftercare_templates
CREATE INDEX idx_templates_organization ON aftercare_templates(organization_id);
CREATE INDEX idx_templates_category ON aftercare_templates(category);
CREATE INDEX idx_templates_active ON aftercare_templates(is_active);

-- ============================================================================
-- Aftercare Instructions Table
-- ============================================================================
CREATE TABLE aftercare_instructions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  encounter_id UUID NOT NULL REFERENCES encounters(id) ON DELETE CASCADE,
  template_id UUID REFERENCES aftercare_templates(id) ON DELETE SET NULL,

  -- Content (may be customized from template)
  content TEXT NOT NULL,

  -- Delivery
  delivery_method VARCHAR(50), -- 'printed', 'texted', 'emailed', 'verbal_only'
  delivered_at TIMESTAMPTZ,

  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for aftercare_instructions
CREATE INDEX idx_aftercare_encounter ON aftercare_instructions(encounter_id);
CREATE INDEX idx_aftercare_template ON aftercare_instructions(template_id);

-- ============================================================================
-- Incoming Leads Table
-- ============================================================================
CREATE TABLE incoming_leads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  person_id UUID REFERENCES persons(id) ON DELETE SET NULL, -- May not be linked yet

  -- Lead details
  source VARCHAR(100), -- 'email', 'phone_call', 'partner_agency', 'community_member'
  source_contact VARCHAR(255), -- Who provided the info

  subject VARCHAR(255),
  content TEXT NOT NULL,

  -- Attachments
  attachment_urls TEXT[], -- S3 paths

  -- Status
  status VARCHAR(50) DEFAULT 'new', -- 'new', 'reviewing', 'acted_on', 'closed'
  assigned_to UUID REFERENCES users(id),

  -- Metadata
  received_at TIMESTAMPTZ DEFAULT NOW(),
  created_by UUID NOT NULL REFERENCES users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for incoming_leads
CREATE INDEX idx_leads_organization ON incoming_leads(organization_id);
CREATE INDEX idx_leads_person ON incoming_leads(person_id);
CREATE INDEX idx_leads_status ON incoming_leads(status);
CREATE INDEX idx_leads_assigned ON incoming_leads(assigned_to);
CREATE INDEX idx_leads_received ON incoming_leads(received_at DESC);

-- ============================================================================
-- Comments
-- ============================================================================
COMMENT ON TABLE aftercare_templates IS 'Reusable aftercare instruction templates';
COMMENT ON TABLE aftercare_instructions IS 'Actual instructions generated/given for encounters';
COMMENT ON TABLE incoming_leads IS 'External information, tips, emails about patients';
COMMENT ON COLUMN aftercare_templates.content IS 'Markdown or plain text content for the template';
COMMENT ON COLUMN aftercare_templates.use_count IS 'Number of times this template has been used';
COMMENT ON COLUMN aftercare_instructions.delivery_method IS 'How the instructions were delivered to the patient';
COMMENT ON COLUMN incoming_leads.source IS 'Where the lead came from (email, phone call, partner agency, etc.)';
COMMENT ON COLUMN incoming_leads.attachment_urls IS 'Array of S3 paths to attachments';
