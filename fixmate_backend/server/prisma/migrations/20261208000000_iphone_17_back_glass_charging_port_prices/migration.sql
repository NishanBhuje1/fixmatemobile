-- Set iPhone 17 series back glass and charging port prices (stored in cents); these were quote only.
-- Screen prices already match thefoneclub.com.au (Premium 299 / 349 / 369, no aftermarket), so they are unchanged.
-- Fails (and changes nothing) unless exactly 6 rows are updated.
-- An empty table (fresh dev or Prisma shadow database) is skipped so `migrate dev` still works.
DO $$
DECLARE
  updated_count INTEGER;
BEGIN
  UPDATE "Pricing" AS p
  SET "price" = v.price, "available" = true, "updatedAt" = CURRENT_TIMESTAMP
  FROM (VALUES
    ('iPhone 17',         'Back Glass Replacement', 17900),
    ('iPhone 17 Pro',     'Back Glass Replacement', 18900),
    ('iPhone 17 Pro Max', 'Back Glass Replacement', 19900),
    ('iPhone 17',         'Charging Port Repair',   19900),
    ('iPhone 17 Pro',     'Charging Port Repair',   21900),
    ('iPhone 17 Pro Max', 'Charging Port Repair',   21900)
  ) AS v(model, issue, price)
  WHERE p."brand" = 'Apple iPhone'
    AND p."model" = v.model
    AND p."issue" = v.issue;

  GET DIAGNOSTICS updated_count = ROW_COUNT;
  IF updated_count <> 6 AND EXISTS (SELECT 1 FROM "Pricing") THEN
    RAISE EXCEPTION 'Expected to update 6 Pricing rows, updated %', updated_count;
  END IF;
END $$;
