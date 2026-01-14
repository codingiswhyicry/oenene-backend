-- Migration: Create Custom Types and Enums
-- Description: Defines all custom PostgreSQL types used throughout the schema
-- Created: 2026-01-14

-- User roles
CREATE TYPE user_role AS ENUM ('provider', 'social_worker', 'admin');

-- Gender options
CREATE TYPE gender_type AS ENUM (
  'male',
  'female',
  'non_binary',
  'transgender_male',
  'transgender_female',
  'other',
  'unknown',
  'declined'
);

-- Insurance status
CREATE TYPE insurance_status_type AS ENUM (
  'medicaid',
  'medicare',
  'va',
  'private',
  'uninsured',
  'unknown'
);

-- Encounter severity
CREATE TYPE severity_type AS ENUM (
  'routine',
  'moderate',
  'urgent',
  'critical'
);

-- Task status
CREATE TYPE task_status AS ENUM (
  'pending',
  'in_progress',
  'attempted',
  'completed',
  'cancelled'
);

-- Referral status
CREATE TYPE referral_status AS ENUM (
  'pending',
  'attempted',
  'appointment_scheduled',
  'completed',
  'declined',
  'lost_contact'
);

-- Task priority
CREATE TYPE priority_type AS ENUM (
  'low',
  'medium',
  'high',
  'urgent'
);

-- Housing status
CREATE TYPE housing_status_type AS ENUM (
  'unsheltered',
  'shelter',
  'transitional',
  'housed_unstable',
  'housed_stable'
);
