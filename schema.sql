-- EventHive schema (PostgreSQL)

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE users (
  id         SERIAL PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(255) NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,
  role       VARCHAR(20) NOT NULL DEFAULT 'attendee'
             CHECK (role IN ('attendee', 'organizer')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE events (
  id              SERIAL PRIMARY KEY,
  title           VARCHAR(200) NOT NULL,
  description     TEXT NOT NULL,
  category        VARCHAR(50) NOT NULL,
  date            TIMESTAMPTZ NOT NULL,
  location        VARCHAR(255) NOT NULL,
  total_seats     INT NOT NULL CHECK (total_seats > 0),
  available_seats INT NOT NULL,
  price           NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  organizer_id    INT NOT NULL REFERENCES users(id),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (available_seats BETWEEN 0 AND total_seats)
);

CREATE TABLE bookings (
  id             SERIAL PRIMARY KEY,
  event_id       INT NOT NULL REFERENCES events(id),
  attendee_id    INT NOT NULL REFERENCES users(id),
  tickets_booked INT NOT NULL CHECK (tickets_booked >= 1),
  total_price    NUMERIC(10,2) NOT NULL CHECK (total_price >= 0),
  status         VARCHAR(20) NOT NULL DEFAULT 'confirmed'
                 CHECK (status IN ('confirmed', 'cancelled')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_users_updated
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_events_updated
BEFORE UPDATE ON events
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bookings_updated
BEFORE UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION set_updated_at();