-- Users
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    mobile VARCHAR(20) NOT NULL UNIQUE,
    role VARCHAR(50) NOT NULL DEFAULT 'FARMER',
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- OTP store (temp, in-memory in Rust; this table is for persistence option)
CREATE TABLE IF NOT EXISTS otp_codes (
    mobile VARCHAR(20) PRIMARY KEY,
    code VARCHAR(10) NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL
);

-- Reports
CREATE TABLE IF NOT EXISTS reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_id UUID NOT NULL REFERENCES users(id),
    report_type VARCHAR(100) NOT NULL,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    location VARCHAR(500),
    status VARCHAR(50) NOT NULL DEFAULT 'SUBMITTED',
    minimum_price BIGINT,
    maximum_price BIGINT,
    average_price BIGINT,
    reject_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Locations
CREATE TABLE IF NOT EXISTS locations (
    id BIGSERIAL PRIMARY KEY,
    state VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    taluka VARCHAR(100) NOT NULL,
    level VARCHAR(50) NOT NULL DEFAULT 'taluka'
);

-- Markets
CREATE TABLE IF NOT EXISTS markets (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location_id BIGINT REFERENCES locations(id),
    distance_km FLOAT
);

-- Notifications
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(500) NOT NULL,
    message TEXT NOT NULL,
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Seed locations
INSERT INTO locations (state, district, taluka, level) VALUES
('Maharashtra', 'Ahmednagar', 'Rahuri', 'taluka'),
('Maharashtra', 'Ahmednagar', 'Sangamner', 'taluka'),
('Maharashtra', 'Ahmednagar', 'Nevasa', 'taluka'),
('Maharashtra', 'Ahmednagar', 'Shrirampur', 'taluka')
ON CONFLICT DO NOTHING;

-- Seed markets
INSERT INTO markets (name, location_id, distance_km) VALUES
('Rahuri APMC', 1, 8.0),
('Ahmednagar APMC', 1, 23.0),
('Shrirampur APMC', 4, 31.0)
ON CONFLICT DO NOTHING;

-- Seed admin user (OTP: 123456)
INSERT INTO users (id, name, mobile, role, status) VALUES
(uuid_generate_v4(), 'Admin User', '9999999999', 'ADMIN', 'ACTIVE')
ON CONFLICT (mobile) DO NOTHING;
