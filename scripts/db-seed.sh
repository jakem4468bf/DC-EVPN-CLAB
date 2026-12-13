#!/bin/bash
L=clab-dc-evpn
until docker exec $L-db pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1; do sleep 1; done
docker exec -i $L-db psql -U postgres <<'SQL'
CREATE TABLE IF NOT EXISTS appointments (id serial PRIMARY KEY, patient text, clinic text, slot timestamptz);
TRUNCATE appointments;
INSERT INTO appointments (patient, clinic, slot) VALUES
 ('Patient 001', 'clinicA', now() + interval '1 day'),
 ('Patient 002', 'clinicB', now() + interval '2 days'),
 ('Patient 003', 'clinicA', now() + interval '3 days');
SQL
echo "Database seeded"
