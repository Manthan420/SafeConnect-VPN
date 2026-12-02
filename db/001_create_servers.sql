-- VPN servers table for SafeConnect-VPN
CREATE TABLE IF NOT EXISTS servers (
  id SERIAL PRIMARY KEY,
  country TEXT NOT NULL,
  city TEXT NOT NULL,
  flag TEXT NOT NULL,
  ping_ms INTEGER NOT NULL DEFAULT 0,
  endpoint TEXT,
  api_url TEXT,
  public_key TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed initial servers (idempotent)
INSERT INTO servers (country, city, flag, ping_ms, endpoint, api_url)
SELECT v.country, v.city, v.flag, v.ping_ms, v.endpoint, v.api_url
FROM (
  VALUES
    ('Canada', 'Toronto (vpn1)', '🇨🇦', 24, '20.104.103.148:51820', 'http://20.104.103.148:3000'),
    ('Canada', 'Toronto (vpn2)', '🇨🇦', 24, '20.220.221.105:51820', 'http://20.220.221.105:3000')
) AS v(country, city, flag, ping_ms, endpoint, api_url)
WHERE NOT EXISTS (
  SELECT 1 FROM servers s
  WHERE s.endpoint = v.endpoint
);
