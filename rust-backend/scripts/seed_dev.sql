-- Development-only seed script. DO NOT execute automatically in production.
-- Run manually against local Postgres when testing Admin moderation & Farmer flows:
--   psql "$DATABASE_URL" -f rust-backend/scripts/seed_dev.sql

INSERT INTO reports (id, submitted_by, report_type, title, description, location, status, minimum_price, maximum_price, average_price)
VALUES
('50000000-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'MARKET_PRICE', 'सोयाबीन बाजार भाव नोंद', 'राहुरी एपीएमसीमधील आजचे सोयाबीन दर तपासले.', 'राहुरी, अहमदनगर', 'SUBMITTED', 4620, 5080, 4860),
('50000000-0000-0000-0000-000000000002', '44444444-4444-4444-4444-444444444444', 'CROP_ADVISORY', 'कांदा चाळ साठवणूक स्थिती', 'अतिरिक्त आर्द्रतेमुळे कांद्याची तपासणी आवश्यक.', 'संगमनेर, अहमदनगर', 'SUBMITTED', NULL, NULL, NULL)
ON CONFLICT (id) DO NOTHING;
