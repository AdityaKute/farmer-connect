-- Preserve the existing comma-separated crop value for API compatibility while
-- introducing the normalized array used by onboarding.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'users'
          AND column_name = 'crops'
          AND data_type <> 'ARRAY'
    ) AND NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'users'
          AND column_name = 'crops_legacy'
    ) THEN
        ALTER TABLE users RENAME COLUMN crops TO crops_legacy;
    END IF;
END $$;

ALTER TABLE users ADD COLUMN IF NOT EXISTS crops TEXT[];
ALTER TABLE users ADD COLUMN IF NOT EXISTS full_name TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS suspension_reason TEXT;

UPDATE users
SET crops = CASE
    WHEN crops_legacy IS NULL OR BTRIM(crops_legacy) = '' THEN ARRAY[]::TEXT[]
    ELSE REGEXP_SPLIT_TO_ARRAY(crops_legacy, '\s*,\s*')
END
WHERE crops IS NULL;

ALTER TABLE users ALTER COLUMN crops SET DEFAULT ARRAY[]::TEXT[];

UPDATE users
SET full_name = name
WHERE full_name IS NULL
  AND BTRIM(name) <> ''
  AND name NOT LIKE 'User %';

UPDATE users
SET onboarding_completed = TRUE
WHERE onboarding_completed = FALSE
  AND NULLIF(BTRIM(full_name), '') IS NOT NULL
  AND NULLIF(BTRIM(village), '') IS NOT NULL
  AND NULLIF(BTRIM(taluka), '') IS NOT NULL
  AND NULLIF(BTRIM(district), '') IS NOT NULL;

CREATE TABLE IF NOT EXISTS support_tickets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    category VARCHAR(20) NOT NULL CHECK (category IN ('account', 'prices', 'app', 'other')),
    subject VARCHAR(60) NOT NULL,
    message VARCHAR(1000) NOT NULL CHECK (char_length(message) BETWEEN 10 AND 1000),
    name VARCHAR(80) NOT NULL CHECK (char_length(name) BETWEEN 2 AND 80),
    contact_mobile VARCHAR(10) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_support_tickets_created_at
    ON support_tickets (created_at DESC);
