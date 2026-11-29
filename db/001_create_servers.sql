-- VPN servers table for SafeConnect-VPN
CREATE TABLE IF NOT EXISTS servers (
  id SERIAL PRIMARY KEY,
  country TEXT NOT NULL,
  city TEXT NOT NULL,
  flag TEXT NOT NULL,
  ping_ms INTEGER NOT NULL DEFAULT 0,
  endpoint TEXT,
  public_key TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed initial servers (idempotent)
INSERT INTO servers (country, city, flag, ping_ms)
SELECT v.country, v.city, v.flag, v.ping_ms
FROM (
  VALUES
    ('Canada', 'Toronto', '🇨🇦', 24),
    ('USA', 'New York', '🇺🇸', 38)
) AS v(country, city, flag, ping_ms)
WHERE NOT EXISTS (
  SELECT 1 FROM servers s
  WHERE s.country = v.country AND s.city = v.city
);
