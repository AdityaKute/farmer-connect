-- Migration 0003: Remove discontinued role support safely (suspend + status_reason,
-- preserve historical reports via submitted_by), and add production tables:
-- audit_log, system_settings, announcements publishing state, and payment orders.
--
-- Reversible down notes (for operator reference, do not auto-run):
--   ALTER TABLE reports RENAME COLUMN submitted_by TO agent_id;
--   DROP TABLE IF EXISTS payment_orders;
--   DROP TABLE IF EXISTS system_settings;
--   DROP TABLE IF EXISTS audit_log;

ALTER TABLE users ADD COLUMN IF NOT EXISTS status_reason TEXT;
ALTER TABLE otp_codes ALTER COLUMN code TYPE VARCHAR(128);

-- Preserve any historical non-Farmer/non-Admin accounts as SUSPENDED with status_reason.
UPDATE users
SET status = 'SUSPENDED',
    status_reason = 'role removed'
WHERE role = 'SHETSAHAKARI';

-- Preserve historical reports while removing legacy role naming from column schema.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'reports' AND column_name = 'agent_id'
    ) THEN
        ALTER TABLE reports RENAME COLUMN agent_id TO submitted_by;
    END IF;
END $$;

-- Extend updates/content items with publish toggle and edit timestamp for Admin Content CRUD.
ALTER TABLE updates ADD COLUMN IF NOT EXISTS published BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE updates ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE updates ADD COLUMN IF NOT EXISTS created_by UUID REFERENCES users(id);

-- System settings store (key-value JSON)
CREATE TABLE IF NOT EXISTS system_settings (
    key VARCHAR(120) PRIMARY KEY,
    value JSONB NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_by UUID REFERENCES users(id)
);

INSERT INTO system_settings (key, value) VALUES
('general', '{
  "maintenanceMode": false,
  "otpExpiryMinutes": 5,
  "supportHours": "8am–8pm",
  "defaultLanguage": "mr",
  "maxUploadMb": 5
}'::jsonb)
ON CONFLICT (key) DO NOTHING;

-- Audit log written by every admin mutation
CREATE TABLE IF NOT EXISTS audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    actor_id UUID REFERENCES users(id),
    action VARCHAR(120) NOT NULL,
    target_type VARCHAR(80) NOT NULL,
    target_id VARCHAR(120) NOT NULL,
    before_state JSONB,
    after_state JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Payment gateway orders & contribution linkage
ALTER TABLE contributions ADD COLUMN IF NOT EXISTS order_id VARCHAR(120);
ALTER TABLE contributions ADD COLUMN IF NOT EXISTS gateway VARCHAR(64) DEFAULT 'razorpay';
ALTER TABLE contributions ADD COLUMN IF NOT EXISTS signature_verified BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS payment_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id VARCHAR(120) NOT NULL UNIQUE,
    campaign_id UUID NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount BIGINT NOT NULL,
    currency VARCHAR(12) NOT NULL DEFAULT 'INR',
    gateway VARCHAR(64) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'CREATED',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
