-- Users & Core Schema
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    mobile VARCHAR(20) NOT NULL UNIQUE,
    role VARCHAR(50) NOT NULL DEFAULT 'FARMER',
    status VARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS otp_codes (
    mobile VARCHAR(20) PRIMARY KEY,
    code VARCHAR(10) NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL
);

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

CREATE TABLE IF NOT EXISTS locations (
    id BIGSERIAL PRIMARY KEY,
    state VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    taluka VARCHAR(100) NOT NULL,
    level VARCHAR(50) NOT NULL DEFAULT 'taluka'
);

CREATE TABLE IF NOT EXISTS markets (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location_id BIGINT REFERENCES locations(id),
    distance_km FLOAT
);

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
('Shrirampur APMC', 4, 31.0),
('संगमनेर एपीएमसी', 2, 34.0),
('नेवासा एपीएमसी', 3, 29.0)
ON CONFLICT DO NOTHING;

-- Seed Admin & Farmer users (OTP: 123456)
INSERT INTO users (id, name, mobile, role, status) VALUES
('11111111-1111-1111-1111-111111111111', 'Admin User', '9999999999', 'ADMIN', 'ACTIVE'),
('44444444-4444-4444-4444-444444444444', 'राजेश पाटील', '9876543210', 'FARMER', 'ACTIVE')
ON CONFLICT (mobile) DO NOTHING;

-- Seed notifications
INSERT INTO notifications (id, user_id, title, message, read)
SELECT 'd1111111-1111-1111-1111-111111111111', u.id, 'सोयाबीनवर चक्री भुंगा इशारा', 'राहुरी तालुक्यातील ३ गावांत प्रादुर्भाव नोंदवला. त्वरित उपाय पहा.', FALSE
FROM users u WHERE u.mobile = '9876543210'
ON CONFLICT DO NOTHING;

INSERT INTO notifications (id, user_id, title, message, read)
SELECT 'd2222222-2222-2222-2222-222222222222', u.id, 'मुळा कालवा पाणी अपडेट', 'उद्या सकाळी ६ वाजेपासून सिंचनासाठी पाणी सुरू होईल.', FALSE
FROM users u WHERE u.mobile = '9876543210'
ON CONFLICT DO NOTHING;
