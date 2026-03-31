CREATE TABLE users (
  id serial PRIMARY KEY,
  username text NOT NULL,
  password text NOT NULL);

INSERT INTO users (username, password)
  VALUES ('admin', '$2a$12$hmj/1nH4B1LDosYr2VQ.6.H/lvZfjFFe4GC/aXN50LYWpxA1nrEVq');

CREATE TABLE truckers (
  id serial PRIMARY KEY,
  name varchar(50) NOT NULL UNIQUE,
  haz_certified boolean);

CREATE TABLE shipments (
  id serial PRIMARY KEY,
  del_date date,
  origin_city varchar(50) NOT NULL,
  origin_state varchar(2) NOT NULL,
  dest_city varchar(50) NOT NULL,
  dest_state varchar(2) NOT NULL,
  hazardous boolean,
  status text CHECK (status IN ('OPEN', 'COMPLETED', 'CANCELLED')),
  trucker_id int NOT NULL REFERENCES truckers(id) ON DELETE CASCADE);

CREATE TABLE addresses (
  id serial PRIMARY KEY,
  street varchar(50),
  city varchar(50) NOT NULL,
  state varchar(2) NOT NULL,
  trucker_id int NOT NULL REFERENCES truckers(id) ON DELETE CASCADE);

INSERT INTO truckers (name, haz_certified) VALUES
  ('ABC Freight', 't'),
  ('XYZ Transportation', 'f'),
  ('Midwest Transport', 't'),
  ('Northern Express', 'f'),
  ('Smith Trucking', 't'),
  ('Southeast Container Co', 'f'),
  ('Rusiecki Cartage', 't');

INSERT INTO addresses (street, city, state, trucker_id) VALUES
  ('123 Main St', 'Los Angeles', 'CA', 1),
  ('456 Oak Ave', 'Houston', 'TX', 2),
  ('789 Pine Blvd', 'Omaha', 'NE', 3),
  ('1001 Elm Ct', 'Minneapolis', 'MN', 4),
  ('3005 Wall St', 'New York', 'NY', 5),
  ('218 Birch Dr', 'Charleston', 'SC', 6),
  ('1338 Michigan Ave', 'Chicago', 'IL', 7);

INSERT INTO shipments (del_date, origin_city, origin_state, dest_city, dest_state, hazardous, status, trucker_id) VALUES
  ('09-17-2024', 'Los Angeles', 'CA', 'Destroit', 'MI', 'f', 'COMPLETED', 1),
  ('09-28-2024', 'Houston', 'TX', 'Dallas', 'TX', 'f', 'COMPLETED', 2),
  ('10-01-2024', 'Chicago', 'IL', 'Madison', 'WI', 'f', 'CANCELLED', 7),
  ('10-05-2024', 'Charleston', 'SC', 'Asheville', 'NC', 't', 'COMPLETED', 5),
  ('10-05-2024', 'Denver', 'CO', 'Houston', 'TX', 'f', 'COMPLETED', 3),
  ('10-07-2024', 'Chicago', 'IL', 'Detroit', 'MI', 't', 'OPEN', 1),
  ('10-08-2024', 'Boston', 'MA', 'New York', 'NY', 'f', 'OPEN', 5),
  ('10-10-2024', 'Chicago', 'IL', 'Dallas', 'TX', 't', 'CANCELLED', 7),
  ('10-10-2024', 'St. Paul', 'MN', 'Columbus', 'OH', 'f', 'OPEN', 4),
  ('10-11-2024', 'Chicago', 'IL', 'Seattle', 'WA', 't', 'OPEN', 7),
  ('10-13-2024', 'Savannah', 'GA', 'Birmingham', 'AL', 'f', 'OPEN', 6),
  ('10-14-2024', 'Chicago', 'IL', 'Houston', 'TX', 't', 'OPEN', 1),
  ('10-16-2024', 'Chicago', 'IL', 'Phoenix', 'AZ', 'f', 'OPEN', 7);
