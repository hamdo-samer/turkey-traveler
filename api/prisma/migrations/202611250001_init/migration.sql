CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  preferred_language VARCHAR(5) NOT NULL DEFAULT 'en',
  nationality VARCHAR(2) NOT NULL DEFAULT 'US',
  phone TEXT,
  password_hash TEXT NOT NULL,
  refresh_token_hash TEXT,
  consented_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE places (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category VARCHAR(20) NOT NULL CHECK (category IN ('landmark','hotel','restaurant','activity')),
  city VARCHAR(50) NOT NULL,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  rating NUMERIC(2,1),
  price_level SMALLINT CHECK (price_level BETWEEN 1 AND 4),
  images_urls TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_places_location ON places USING GIST (location);
CREATE INDEX idx_places_city_category ON places (city, category);

CREATE TABLE place_translations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  place_id UUID NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  language_code VARCHAR(5) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  historical_info TEXT,
  visiting_tips TEXT,
  UNIQUE (place_id, language_code)
);

CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  place_id UUID NOT NULL REFERENCES places(id),
  booking_type VARCHAR(10) NOT NULL CHECK (booking_type IN ('hotel','table','ticket')),
  check_in_date DATE NOT NULL,
  guests_count SMALLINT NOT NULL CHECK (guests_count BETWEEN 1 AND 20),
  total_price_try NUMERIC(10,2) NOT NULL CHECK (total_price_try > 0),
  status VARCHAR(12) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','confirmed','cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL REFERENCES bookings(id),
  provider VARCHAR(10) NOT NULL DEFAULT 'iyzico',
  iyzico_payment_id TEXT,
  amount NUMERIC(10,2) NOT NULL,
  currency VARCHAR(3) NOT NULL DEFAULT 'TRY',
  status VARCHAR(12) NOT NULL,
  raw_response JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE emergency_contacts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  country_code VARCHAR(2) NOT NULL,
  country_name TEXT NOT NULL,
  city VARCHAR(50) NOT NULL,
  address TEXT NOT NULL,
  phone TEXT NOT NULL,
  emergency_numbers JSONB NOT NULL
);

ALTER TABLE places ADD CONSTRAINT places_rating_range CHECK (rating IS NULL OR rating BETWEEN 0 AND 5);
CREATE INDEX idx_emergency_contacts_country_city ON emergency_contacts(country_code, city);
