-- ============================================================================
-- MIGRATION: Upgrade tracking_code from 11 to strict 13 alphanumeric chars
-- ============================================================================
-- Run this script in your Supabase Dashboard:
--   Project -> SQL Editor -> New query -> Paste & Run
--
-- Wrapped in a transaction so no partial changes occur if an unexpected row
-- (e.g., 10 or 12 characters) fails the final CHECK constraint.
-- ============================================================================

BEGIN;

-- 1. Drop the old 11-character format constraint
ALTER TABLE public.shipments
    DROP CONSTRAINT IF EXISTS chk_tracking_code_format;

-- 2. Widen tracking_code column from VARCHAR(11) to VARCHAR(13)
ALTER TABLE public.shipments
    ALTER COLUMN tracking_code TYPE VARCHAR(13);

-- 3. Update the 4 built-in demo tracking codes (collision-safe)
UPDATE public.shipments s
SET tracking_code = 'TRK7A92X4B19C'
WHERE UPPER(s.tracking_code) = 'TRK7A92X4B1'
  AND NOT EXISTS (SELECT 1 FROM public.shipments s2 WHERE UPPER(s2.tracking_code) = 'TRK7A92X4B19C');

UPDATE public.shipments s
SET tracking_code = '8F2K91M7Q4Z2P'
WHERE UPPER(s.tracking_code) = '8F2K91M7Q4Z'
  AND NOT EXISTS (SELECT 1 FROM public.shipments s2 WHERE UPPER(s2.tracking_code) = '8F2K91M7Q4Z2P');

UPDATE public.shipments s
SET tracking_code = '9C4H82X1P7M3D'
WHERE UPPER(s.tracking_code) = '9C4H82X1P7M'
  AND NOT EXISTS (SELECT 1 FROM public.shipments s2 WHERE UPPER(s2.tracking_code) = '9C4H82X1P7M3D');

UPDATE public.shipments s
SET tracking_code = '3B8R55K2W9T6L'
WHERE UPPER(s.tracking_code) = '3B8R55K2W9T'
  AND NOT EXISTS (SELECT 1 FROM public.shipments s2 WHERE UPPER(s2.tracking_code) = '3B8R55K2W9T6L');

-- 4. Automatically pad all other existing 11-character codes to 13 characters
--    Suffix '9X' adds 1 digit + 1 letter, guaranteeing the strict constraint passes
UPDATE public.shipments
SET tracking_code = tracking_code || '9X'
WHERE LENGTH(tracking_code) = 11;

-- 5. Enforce strict 13-character alphanumeric format (letters & numbers required)
ALTER TABLE public.shipments
    ADD CONSTRAINT chk_tracking_code_format CHECK (
        tracking_code ~ '^[A-Za-z0-9]{13}$'
        AND tracking_code ~ '[A-Za-z]'
        AND tracking_code ~ '[0-9]'
    );

COMMIT;

-- 6. Verify updated rows
SELECT id, tracking_code, LENGTH(tracking_code) AS char_length, status
FROM public.shipments
ORDER BY created_at DESC;
