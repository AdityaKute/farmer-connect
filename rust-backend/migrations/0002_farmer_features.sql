-- Migration 0002: Add Farmer registration fields, market rates,
-- updates, polls, fundraising campaigns, and Farm AI conversation persistence.
-- (Historical SHETSAHAKARI accounts and reports are preserved non-destructively in 0003.)

-- Farmer profile & registration fields
ALTER TABLE users ADD COLUMN IF NOT EXISTS district VARCHAR(120) DEFAULT 'Ahmednagar';
ALTER TABLE users ADD COLUMN IF NOT EXISTS taluka VARCHAR(120) DEFAULT 'Rahuri';
ALTER TABLE users ADD COLUMN IF NOT EXISTS village VARCHAR(120) DEFAULT 'राहुरी';
ALTER TABLE users ADD COLUMN IF NOT EXISTS crops TEXT DEFAULT 'सोयाबीन, कांदा, बाजरी';
ALTER TABLE users ADD COLUMN IF NOT EXISTS land_acres DOUBLE PRECISION DEFAULT 4.5;
ALTER TABLE users ADD COLUMN IF NOT EXISTS irrigation VARCHAR(120) DEFAULT 'विहीर, ठिबक';

-- Market rates table
CREATE TABLE IF NOT EXISTS market_rates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crop VARCHAR(120) NOT NULL,
    crop_en VARCHAR(120) NOT NULL,
    district VARCHAR(120) NOT NULL,
    taluka VARCHAR(120) NOT NULL,
    market_name VARCHAR(200) NOT NULL,
    unit VARCHAR(60) NOT NULL DEFAULT 'Quintal',
    min_price BIGINT NOT NULL,
    max_price BIGINT NOT NULL,
    avg_price BIGINT NOT NULL,
    change_pct VARCHAR(24) NOT NULL DEFAULT '+0.0%',
    verified BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Updates table
CREATE TABLE IF NOT EXISTS updates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category VARCHAR(80) NOT NULL,
    tone VARCHAR(24) NOT NULL DEFAULT 'blue',
    title VARCHAR(300) NOT NULL,
    summary TEXT NOT NULL,
    location VARCHAR(200) NOT NULL,
    urgent BOOLEAN NOT NULL DEFAULT FALSE,
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Polls & votes
CREATE TABLE IF NOT EXISTS polls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    question VARCHAR(280) NOT NULL,
    district VARCHAR(120) NOT NULL DEFAULT 'Ahmednagar',
    ends_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '7 days'),
    closed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS poll_options (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    poll_id UUID NOT NULL REFERENCES polls(id) ON DELETE CASCADE,
    label VARCHAR(160) NOT NULL,
    votes BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS poll_votes (
    poll_id UUID NOT NULL REFERENCES polls(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    option_id UUID NOT NULL REFERENCES poll_options(id) ON DELETE CASCADE,
    voted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (poll_id, user_id)
);

-- Fundraising campaigns & contributions
CREATE TABLE IF NOT EXISTS campaigns (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(240) NOT NULL,
    beneficiary VARCHAR(200) NOT NULL,
    location VARCHAR(200) NOT NULL,
    story TEXT NOT NULL,
    goal_amount BIGINT NOT NULL,
    raised_amount BIGINT NOT NULL DEFAULT 0,
    contributor_count BIGINT NOT NULL DEFAULT 0,
    verified BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS contributions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    campaign_id UUID NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount BIGINT NOT NULL,
    payment_method VARCHAR(40) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'SUCCESS',
    receipt_code VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Farm AI conversations & messages
CREATE TABLE IF NOT EXISTS ai_conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL DEFAULT 'नवीन चर्चा / New Chat',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ai_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES ai_conversations(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Seed market rates
INSERT INTO market_rates (id, crop, crop_en, district, taluka, market_name, unit, min_price, max_price, avg_price, change_pct, verified) VALUES
('10000000-0000-0000-0000-000000000001', 'सोयाबीन', 'Soybean', 'Ahmednagar', 'Rahuri', 'राहुरी एपीएमसी', 'Quintal', 4620, 5080, 4860, '+2.4%', TRUE),
('10000000-0000-0000-0000-000000000002', 'कांदा', 'Onion', 'Ahmednagar', 'Rahuri', 'नगर एपीएमसी', 'Quintal', 1850, 2350, 2150, '+5.2%', TRUE),
('10000000-0000-0000-0000-000000000003', 'बाजरी', 'Bajra', 'Ahmednagar', 'Shrirampur', 'श्रीरामपूर एपीएमसी', 'Quintal', 2250, 2550, 2410, '-0.6%', TRUE),
('10000000-0000-0000-0000-000000000004', 'गहू', 'Wheat', 'Ahmednagar', 'Sangamner', 'संगमनेर एपीएमसी', 'Quintal', 2050, 2400, 2225, '+1.8%', TRUE),
('10000000-0000-0000-0000-000000000005', 'टोमॅटो', 'Tomato', 'Ahmednagar', 'Nevasa', 'नेवासा एपीएमसी', 'Quintal', 1900, 2500, 2200, '-2.1%', FALSE)
ON CONFLICT DO NOTHING;

-- Seed updates
INSERT INTO updates (id, category, tone, title, summary, location, urgent) VALUES
('20000000-0000-0000-0000-000000000001', 'रोग व कीड', 'red', 'सोयाबीनवर चक्री भुंगा आढळला', 'राहुरी तालुक्यातील तीन गावांमध्ये प्रादुर्भाव नोंदवला. शेताची पाहणी करून पिवळे चिकट सापळे लावा.', 'राहुरी, अहमदनगर', TRUE),
('20000000-0000-0000-0000-000000000002', 'पाणी', 'blue', 'मुळा उजवा कालवा उद्या सुरू', 'उद्या सकाळी ६ ते रात्री ८ वाजेपर्यंत सिंचनासाठी आवर्तन सोडण्यात येईल.', 'राहुरी विभाग', FALSE),
('20000000-0000-0000-0000-000000000003', 'हवामान', 'amber', 'पुढील ४८ तासांत मध्यम पाऊस', 'अहमदनगर जिल्ह्यात विजांच्या कडकडाटासह पावसाचा अंदाज. फवारणी पुढे ढकला.', 'अहमदनगर जिल्हा', FALSE),
('20000000-0000-0000-0000-000000000004', 'निविष्ठा', 'green', 'युरिया आणि DAP साठा उपलब्ध', 'राहुरी कृषी सेवा केंद्रात नवीन साठा उपलब्ध झाला आहे. आधार कार्ड सोबत आणा.', 'राहुरी, अहमदनगर', FALSE)
ON CONFLICT DO NOTHING;

-- Seed polls & options
INSERT INTO polls (id, question, district, ends_at, closed) VALUES
('30000000-0000-0000-0000-000000000001', 'या हंगामात सर्वाधिक नुकसान कशामुळे झाले?', 'Ahmednagar', NOW() + INTERVAL '5 days', FALSE),
('30000000-0000-0000-0000-000000000002', 'सरकारने कोणत्या सुविधेवर जास्त लक्ष द्यावे?', 'Ahmednagar', NOW() + INTERVAL '12 days', FALSE)
ON CONFLICT DO NOTHING;

INSERT INTO poll_options (id, poll_id, label, votes) VALUES
('31000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', 'अतिवृष्टी', 142),
('31000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', 'दुष्काळ', 89),
('31000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000001', 'कीड', 56),
('31000000-0000-0000-0000-000000000004', '30000000-0000-0000-0000-000000000001', 'बाजारभाव घट', 73),
('31000000-0000-0000-0000-000000000005', '30000000-0000-0000-0000-000000000002', 'कर्जमाफी', 234),
('31000000-0000-0000-0000-000000000006', '30000000-0000-0000-0000-000000000002', 'सिंचन', 187),
('31000000-0000-0000-0000-000000000007', '30000000-0000-0000-0000-000000000002', 'बाजार सुधारणा', 145)
ON CONFLICT DO NOTHING;

-- Seed fundraising campaigns
INSERT INTO campaigns (id, title, beneficiary, location, story, goal_amount, raised_amount, contributor_count, verified) VALUES
('40000000-0000-0000-0000-000000000001', 'गारपीटग्रस्त कांदा उत्पादकांना तातडीची मदत', 'राहुरी तालुका शेतकरी गट', 'राहुरी, अहमदनगर', 'अवकाळी गारपिटीमुळे २८ एकर कांदा पिकाचे नुकसान झाले आहे. बियाणे व खतांच्या पुनर्रोपणासाठी मदत निधी.', 150000, 92500, 64, TRUE),
('40000000-0000-0000-0000-000000000002', 'सौर ऊर्जा पंप व ठिबक सिंचन प्रकल्प', 'नेवासा लघु सिंचन सोसायटी', 'नेवासा, अहमदनगर', 'दुष्काळी भागातील १२ अल्पभूधारक शेतकऱ्यांसाठी सामुदायिक सौर सिंचन प्रकल्प.', 250000, 210000, 118, TRUE)
ON CONFLICT DO NOTHING;
