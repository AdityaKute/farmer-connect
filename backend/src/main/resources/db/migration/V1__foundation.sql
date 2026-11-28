CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE app_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) NOT NULL UNIQUE,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255),
    role VARCHAR(16) NOT NULL CHECK (role IN ('FARMER', 'SHETSAHAKARI', 'ADMIN')),
    status VARCHAR(16) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('ACTIVE', 'SUSPENDED', 'PENDING')),
    locale VARCHAR(5) NOT NULL DEFAULT 'mr',
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID,
    updated_by UUID
);

CREATE TABLE states (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(16) NOT NULL UNIQUE,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE districts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    state_id UUID NOT NULL REFERENCES states(id),
    code VARCHAR(32) NOT NULL,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,
    UNIQUE (state_id, code)
);

CREATE TABLE talukas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    district_id UUID NOT NULL REFERENCES districts(id),
    code VARCHAR(32) NOT NULL,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,
    UNIQUE (district_id, code)
);

CREATE TABLE villages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    taluka_id UUID NOT NULL REFERENCES talukas(id),
    code VARCHAR(32) NOT NULL,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,
    UNIQUE (taluka_id, code)
);

CREATE TABLE crops (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(32) NOT NULL UNIQUE,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    category VARCHAR(64),
    default_unit VARCHAR(32) NOT NULL DEFAULT 'QUINTAL',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE markets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    taluka_id UUID REFERENCES talukas(id),
    code VARCHAR(32) UNIQUE,
    name_mr VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE market_prices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    market_id UUID NOT NULL REFERENCES markets(id),
    crop_id UUID NOT NULL REFERENCES crops(id),
    price_date DATE NOT NULL,
    min_price NUMERIC(12,2),
    max_price NUMERIC(12,2),
    average_price NUMERIC(12,2),
    modal_price NUMERIC(12,2),
    price_unit VARCHAR(16) NOT NULL DEFAULT 'QUINTAL'
        CHECK (price_unit IN ('QUINTAL', 'KG', 'TONNE')),
    arrivals_quintals NUMERIC(14,2),
    source VARCHAR(32) NOT NULL
        CHECK (source IN ('APMC_OFFICIAL', 'AGENT_VERIFIED', 'ADMIN_ENTRY')),
    verified BOOLEAN NOT NULL DEFAULT FALSE,
    fetched_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (market_id, crop_id, price_date, source)
);

CREATE TABLE report_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    key VARCHAR(64) NOT NULL UNIQUE,
    label_mr VARCHAR(255) NOT NULL,
    label_en VARCHAR(255) NOT NULL,
    payload_schema JSONB NOT NULL DEFAULT '{}'::jsonb,
    publish_target VARCHAR(32),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE system_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    key VARCHAR(128) NOT NULL UNIQUE,
    value JSONB NOT NULL DEFAULT '{}'::jsonb,
    version BIGINT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_app_users_role_status ON app_users(role, status);
CREATE INDEX idx_districts_state ON districts(state_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_talukas_district ON talukas(district_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_villages_taluka ON villages(taluka_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_markets_taluka_active ON markets(taluka_id, active) WHERE deleted_at IS NULL;
CREATE INDEX idx_market_prices_lookup ON market_prices(market_id, crop_id, price_date DESC);

CREATE TABLE agricultural_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_type VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(4000),
    location_text VARCHAR(255) NOT NULL,
    minimum_price NUMERIC(12,2),
    maximum_price NUMERIC(12,2),
    average_price NUMERIC(12,2),
    suspicious BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(16) NOT NULL
        CHECK (status IN ('SUBMITTED','UNDER_REVIEW','APPROVED','REJECTED','PUBLISHED')),
    rejection_reason TEXT,
    submitted_by UUID NOT NULL REFERENCES app_users(id),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    message VARCHAR(2000) NOT NULL,
    recipient_id UUID NOT NULL REFERENCES app_users(id),
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_id UUID REFERENCES app_users(id),
    action VARCHAR(128) NOT NULL,
    entity_type VARCHAR(128),
    entity_id VARCHAR(128),
    detail JSONB,
    ip VARCHAR(64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_agricultural_reports_status ON agricultural_reports(status);
CREATE INDEX idx_notifications_recipient ON notifications(recipient_id, created_at DESC);

INSERT INTO states (code, name_mr, name_en)
VALUES ('MH', 'महाराष्ट्र', 'Maharashtra');

WITH mh AS (SELECT id FROM states WHERE code = 'MH')
INSERT INTO districts (state_id, code, name_mr, name_en)
SELECT mh.id, 'AHMEDNAGAR', 'अहमदनगर', 'Ahmednagar' FROM mh;

WITH ahmednagar AS (SELECT id FROM districts WHERE code = 'AHMEDNAGAR')
INSERT INTO talukas (district_id, code, name_mr, name_en)
SELECT ahmednagar.id, 'RAHURI', 'राहुरी', 'Rahuri' FROM ahmednagar
UNION ALL
SELECT ahmednagar.id, 'SANGAMNER', 'संगमनेर', 'Sangamner' FROM ahmednagar
UNION ALL
SELECT ahmednagar.id, 'SHRIRAMPUR', 'श्रीरामपूर', 'Shrirampur' FROM ahmednagar;

WITH rahuri AS (SELECT id FROM talukas WHERE code = 'RAHURI')
INSERT INTO villages (taluka_id, code, name_mr, name_en)
SELECT rahuri.id, 'RAHURI_VILLAGE', 'राहुरी', 'Rahuri' FROM rahuri;

INSERT INTO crops (code, name_mr, name_en, category, default_unit)
VALUES
    ('SOYBEAN', 'सोयाबीन', 'Soybean', 'Oilseeds', 'QUINTAL'),
    ('ONION', 'कांदा', 'Onion', 'Vegetables', 'QUINTAL'),
    ('BAJRA', 'बाजरी', 'Pearl millet', 'Cereals', 'QUINTAL'),
    ('UREA', 'युरिया', 'Urea', 'Inputs', 'BAG'),
    ('DAP', 'DAP', 'DAP', 'Inputs', 'BAG');

INSERT INTO report_types (key, label_mr, label_en, payload_schema, publish_target)
VALUES
    ('MARKET_PRICE', 'बाजार भाव', 'Market price', '{"required":["cropId","marketId","averagePrice"]}', 'MARKET_PRICE'),
    ('PEST_OUTBREAK', 'रोग व कीड', 'Pest outbreak', '{"required":["cropId","location","description"]}', 'UPDATE'),
    ('WATER_AVAILABILITY', 'पाणी उपलब्धता', 'Water availability', '{"required":["location","description"]}', 'UPDATE'),
    ('INPUT_STOCK', 'निविष्ठा साठा', 'Input stock', '{"required":["item","quantity","location"]}', 'INPUT_STOCK'),
    ('CROP_CONDITION', 'पीक स्थिती', 'Crop condition', '{"required":["cropId","location","condition"]}', 'UPDATE');

INSERT INTO system_settings (key, value)
VALUES
    ('support', '{"phone":null,"whatsapp":null,"hours":"8am-8pm"}'::jsonb),
    ('price_deviation_threshold_percent', '{"value":15}'::jsonb),
    ('report_sla_hours', '{"value":24}'::jsonb),
    ('ai_enabled', '{"value":false}'::jsonb);
