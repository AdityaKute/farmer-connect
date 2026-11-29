-- Migration 0005: Finish SHETSAHAKARI suspension fields, convert users.land_acres
-- to NUMERIC(5,1), repair double-encoded LATIN1/CP1252 UTF-8 mojibake idempotently,
-- and add bilingual name_mr / name_en columns for crops, markets, and announcements.

-- 1. Guarantee every historical SHETSAHAKARI user is suspended with reason 'role removed'
--    while keeping their submitted reports untouched.
UPDATE users
SET status = 'SUSPENDED',
    status_reason = 'role removed',
    suspension_reason = 'role removed'
WHERE role = 'SHETSAHAKARI';

-- 2. Enforce NUMERIC(5,1) and range 0..=500 on users.land_acres.
ALTER TABLE users
    ALTER COLUMN land_acres TYPE NUMERIC(5,1)
    USING ROUND(GREATEST(0, LEAST(500, COALESCE(land_acres, 0)))::numeric, 1);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'chk_users_land_acres_range'
    ) THEN
        ALTER TABLE users
            ADD CONSTRAINT chk_users_land_acres_range
            CHECK (land_acres IS NULL OR (land_acres >= 0 AND land_acres <= 500));
    END IF;
END $$;

-- 3. Pure-ASCII mojibake marker detector & idempotent CP1252/LATIN1 -> UTF-8 decoder.
CREATE OR REPLACE FUNCTION pg_temp.fc_has_mojibake(src TEXT) RETURNS BOOLEAN
LANGUAGE sql IMMUTABLE AS $$
    SELECT src IS NOT NULL AND src ~ (
        chr(195) || '|' ||
        chr(224) || chr(164) || '|' ||
        chr(224) || chr(165) || '|' ||
        chr(194)
    );
$$;

CREATE OR REPLACE FUNCTION pg_temp.fc_fix_mojibake(src TEXT) RETURNS TEXT
LANGUAGE plpgsql AS $$
DECLARE
    out_bytes BYTEA := ''::bytea;
    idx INT;
    cp INT;
    b INT;
BEGIN
    IF NOT pg_temp.fc_has_mojibake(src) THEN
        RETURN src;
    END IF;
    FOR idx IN 1..char_length(src) LOOP
        cp := ascii(substr(src, idx, 1));
        b := CASE cp
            WHEN 8364 THEN 128 WHEN 8218 THEN 130 WHEN 402  THEN 131 WHEN 8222 THEN 132
            WHEN 8230 THEN 133 WHEN 8224 THEN 134 WHEN 8225 THEN 135 WHEN 710  THEN 136
            WHEN 8240 THEN 137 WHEN 352  THEN 138 WHEN 8249 THEN 139 WHEN 338  THEN 140
            WHEN 381  THEN 142 WHEN 8216 THEN 145 WHEN 8217 THEN 146 WHEN 8220 THEN 147
            WHEN 8221 THEN 148 WHEN 8226 THEN 149 WHEN 8211 THEN 150 WHEN 8212 THEN 151
            WHEN 732  THEN 152 WHEN 8482 THEN 153 WHEN 353  THEN 154 WHEN 8250 THEN 155
            WHEN 339  THEN 156 WHEN 382  THEN 158 WHEN 376  THEN 159
            ELSE CASE WHEN cp <= 255 THEN cp ELSE -1 END
        END;
        IF b < 0 THEN
            RETURN src;
        END IF;
        out_bytes := out_bytes || decode(lpad(to_hex(b), 2, '0'), 'hex');
    END LOOP;
    RETURN convert_from(out_bytes, 'UTF8');
EXCEPTION WHEN OTHERS THEN
    RETURN src;
END;
$$;

ALTER TABLE market_rates ADD COLUMN IF NOT EXISTS name_mr TEXT;
ALTER TABLE market_rates ADD COLUMN IF NOT EXISTS name_en TEXT;
ALTER TABLE market_rates ADD COLUMN IF NOT EXISTS market_name_mr TEXT;
ALTER TABLE market_rates ADD COLUMN IF NOT EXISTS market_name_en TEXT;
ALTER TABLE markets ADD COLUMN IF NOT EXISTS name_mr TEXT;
ALTER TABLE markets ADD COLUMN IF NOT EXISTS name_en TEXT;
ALTER TABLE updates ADD COLUMN IF NOT EXISTS name_mr TEXT;
ALTER TABLE updates ADD COLUMN IF NOT EXISTS name_en TEXT;
ALTER TABLE updates ADD COLUMN IF NOT EXISTS summary_en TEXT;
ALTER TABLE updates ADD COLUMN IF NOT EXISTS category_en TEXT;

UPDATE users
SET name = pg_temp.fc_fix_mojibake(name),
    full_name = pg_temp.fc_fix_mojibake(full_name),
    village = pg_temp.fc_fix_mojibake(village),
    taluka = pg_temp.fc_fix_mojibake(taluka),
    district = pg_temp.fc_fix_mojibake(district),
    irrigation = pg_temp.fc_fix_mojibake(irrigation),
    status_reason = pg_temp.fc_fix_mojibake(status_reason),
    suspension_reason = pg_temp.fc_fix_mojibake(suspension_reason),
    crops_legacy = pg_temp.fc_fix_mojibake(crops_legacy),
    crops = CASE
        WHEN crops IS NULL THEN NULL
        ELSE ARRAY(SELECT pg_temp.fc_fix_mojibake(c) FROM unnest(crops) AS c)
    END
WHERE pg_temp.fc_has_mojibake(name)
   OR pg_temp.fc_has_mojibake(full_name)
   OR pg_temp.fc_has_mojibake(village)
   OR pg_temp.fc_has_mojibake(taluka)
   OR pg_temp.fc_has_mojibake(district)
   OR pg_temp.fc_has_mojibake(irrigation)
   OR pg_temp.fc_has_mojibake(status_reason)
   OR pg_temp.fc_has_mojibake(suspension_reason)
   OR pg_temp.fc_has_mojibake(crops_legacy)
   OR EXISTS (
        SELECT 1 FROM unnest(COALESCE(crops, ARRAY[]::TEXT[])) AS c
        WHERE pg_temp.fc_has_mojibake(c)
   );

UPDATE market_rates
SET crop = pg_temp.fc_fix_mojibake(crop),
    crop_en = pg_temp.fc_fix_mojibake(crop_en),
    name_mr = pg_temp.fc_fix_mojibake(name_mr),
    name_en = pg_temp.fc_fix_mojibake(name_en),
    district = pg_temp.fc_fix_mojibake(district),
    taluka = pg_temp.fc_fix_mojibake(taluka),
    market_name = pg_temp.fc_fix_mojibake(market_name),
    market_name_mr = pg_temp.fc_fix_mojibake(market_name_mr),
    market_name_en = pg_temp.fc_fix_mojibake(market_name_en),
    unit = pg_temp.fc_fix_mojibake(unit)
WHERE pg_temp.fc_has_mojibake(crop)
   OR pg_temp.fc_has_mojibake(crop_en)
   OR pg_temp.fc_has_mojibake(name_mr)
   OR pg_temp.fc_has_mojibake(name_en)
   OR pg_temp.fc_has_mojibake(district)
   OR pg_temp.fc_has_mojibake(taluka)
   OR pg_temp.fc_has_mojibake(market_name)
   OR pg_temp.fc_has_mojibake(market_name_mr)
   OR pg_temp.fc_has_mojibake(market_name_en)
   OR pg_temp.fc_has_mojibake(unit);

UPDATE updates
SET category = pg_temp.fc_fix_mojibake(category),
    category_en = pg_temp.fc_fix_mojibake(category_en),
    title = pg_temp.fc_fix_mojibake(title),
    name_mr = pg_temp.fc_fix_mojibake(name_mr),
    name_en = pg_temp.fc_fix_mojibake(name_en),
    summary = pg_temp.fc_fix_mojibake(summary),
    summary_en = pg_temp.fc_fix_mojibake(summary_en),
    location = pg_temp.fc_fix_mojibake(location)
WHERE pg_temp.fc_has_mojibake(category)
   OR pg_temp.fc_has_mojibake(category_en)
   OR pg_temp.fc_has_mojibake(title)
   OR pg_temp.fc_has_mojibake(name_mr)
   OR pg_temp.fc_has_mojibake(name_en)
   OR pg_temp.fc_has_mojibake(summary)
   OR pg_temp.fc_has_mojibake(summary_en)
   OR pg_temp.fc_has_mojibake(location);

UPDATE markets
SET name = pg_temp.fc_fix_mojibake(name),
    name_mr = pg_temp.fc_fix_mojibake(name_mr),
    name_en = pg_temp.fc_fix_mojibake(name_en)
WHERE pg_temp.fc_has_mojibake(name)
   OR pg_temp.fc_has_mojibake(name_mr)
   OR pg_temp.fc_has_mojibake(name_en);

UPDATE polls
SET question = pg_temp.fc_fix_mojibake(question),
    district = pg_temp.fc_fix_mojibake(district)
WHERE pg_temp.fc_has_mojibake(question)
   OR pg_temp.fc_has_mojibake(district);

UPDATE poll_options
SET label = pg_temp.fc_fix_mojibake(label)
WHERE pg_temp.fc_has_mojibake(label);

UPDATE campaigns
SET title = pg_temp.fc_fix_mojibake(title),
    beneficiary = pg_temp.fc_fix_mojibake(beneficiary),
    location = pg_temp.fc_fix_mojibake(location),
    story = pg_temp.fc_fix_mojibake(story)
WHERE pg_temp.fc_has_mojibake(title)
   OR pg_temp.fc_has_mojibake(beneficiary)
   OR pg_temp.fc_has_mojibake(location)
   OR pg_temp.fc_has_mojibake(story);

UPDATE reports
SET report_type = pg_temp.fc_fix_mojibake(report_type),
    title = pg_temp.fc_fix_mojibake(title),
    description = pg_temp.fc_fix_mojibake(description),
    location = pg_temp.fc_fix_mojibake(location),
    reject_reason = pg_temp.fc_fix_mojibake(reject_reason)
WHERE pg_temp.fc_has_mojibake(report_type)
   OR pg_temp.fc_has_mojibake(title)
   OR pg_temp.fc_has_mojibake(description)
   OR pg_temp.fc_has_mojibake(location)
   OR pg_temp.fc_has_mojibake(reject_reason);

UPDATE notifications
SET title = pg_temp.fc_fix_mojibake(title),
    message = pg_temp.fc_fix_mojibake(message)
WHERE pg_temp.fc_has_mojibake(title)
   OR pg_temp.fc_has_mojibake(message);

UPDATE ai_conversations
SET title = pg_temp.fc_fix_mojibake(title)
WHERE pg_temp.fc_has_mojibake(title);

UPDATE ai_messages
SET content = pg_temp.fc_fix_mojibake(content)
WHERE pg_temp.fc_has_mojibake(content);

-- 4. Backfill clean bilingual name_mr / name_en values after mojibake repair.
UPDATE market_rates
SET name_mr = COALESCE(NULLIF(name_mr, ''), crop),
    name_en = COALESCE(NULLIF(name_en, ''), crop_en),
    market_name_mr = COALESCE(NULLIF(market_name_mr, ''), market_name),
    market_name_en = CASE market_name
        WHEN 'राहुरी एपीएमसी' THEN 'Rahuri APMC'
        WHEN 'नगर एपीएमसी' THEN 'Ahmednagar APMC'
        WHEN 'श्रीरामपूर एपीएमसी' THEN 'Shrirampur APMC'
        WHEN 'संगमनेर एपीएमसी' THEN 'Sangamner APMC'
        WHEN 'नेवासा एपीएमसी' THEN 'Nevasa APMC'
        ELSE COALESCE(NULLIF(market_name_en, ''), market_name)
    END;

UPDATE markets
SET name_mr = CASE name
        WHEN 'Rahuri APMC' THEN 'राहुरी एपीएमसी'
        WHEN 'Ahmednagar APMC' THEN 'अहमदनगर एपीएमसी'
        WHEN 'Shrirampur APMC' THEN 'श्रीरामपूर एपीएमसी'
        ELSE COALESCE(NULLIF(name_mr, ''), name)
    END,
    name_en = CASE name
        WHEN 'संगमनेर एपीएमसी' THEN 'Sangamner APMC'
        WHEN 'नेवासा एपीएमसी' THEN 'Nevasa APMC'
        ELSE COALESCE(NULLIF(name_en, ''), name)
    END;

UPDATE updates
SET name_mr = COALESCE(NULLIF(name_mr, ''), title),
    name_en = CASE title
        WHEN 'सोयाबीनवर चक्री भुंगा आढळला' THEN 'Girdle beetle reported in soybean crops'
        WHEN 'मुळा उजवा कालवा उद्या सुरू' THEN 'Mula Right Canal water release starts tomorrow'
        WHEN 'पुढील ४८ तासांत मध्यम पाऊस' THEN 'Moderate rainfall forecast over the next 48 hours'
        WHEN 'युरिया आणि DAP साठा उपलब्ध' THEN 'Urea and DAP stock now available'
        ELSE COALESCE(NULLIF(name_en, ''), title)
    END,
    summary_en = CASE title
        WHEN 'सोयाबीनवर चक्री भुंगा आढळला' THEN 'Mild infestation noticed in Rahuri taluka. Check leaf petioles early and spray only after verifying dosage.'
        WHEN 'मुळा उजवा कालवा उद्या सुरू' THEN 'Irrigation release for Rahuri and Nevasa zones opens at 6:00 AM tomorrow. Inspect field channels.'
        WHEN 'पुढील ४८ तासांत मध्यम पाऊस' THEN 'Possibility of 25-35 mm rainfall in Ahmednagar district. Postpone spraying accordingly.'
        WHEN 'युरिया आणि DAP साठा उपलब्ध' THEN 'Fresh fertilizer stock has arrived at Taluka Cooperative Society. Carry Aadhaar Card and 7/12 extract.'
        ELSE COALESCE(NULLIF(summary_en, ''), summary)
    END,
    category_en = CASE category
        WHEN 'पीक सल्ला' THEN 'Crop Advisory'
        WHEN 'पाणी / सिंचन' THEN 'Water & Irrigation'
        WHEN 'हवामान' THEN 'Weather'
        WHEN 'निविष्ठा / बियाणे' THEN 'Inputs & Seeds'
        ELSE COALESCE(NULLIF(category_en, ''), category)
    END;
