-- ============================================================================
-- LokSangam OS - Optional PostGIS Upgrade Script
-- Run this ONLY if the target PostgreSQL instance has the postgis package
-- installed (e.g., postgis/postgis container or managed Postgres with PostGIS).
-- ============================================================================

\set ON_ERROR_STOP on

CREATE EXTENSION IF NOT EXISTS postgis;

ALTER TABLE geography.administrative_units
    ADD COLUMN IF NOT EXISTS boundary_geom GEOMETRY(MULTIPOLYGON, 4326),
    ADD COLUMN IF NOT EXISTS centroid_geom GEOMETRY(POINT, 4326);

ALTER TABLE geography.geo_boundaries
    ADD COLUMN IF NOT EXISTS boundary GEOMETRY(MULTIPOLYGON, 4326),
    ADD COLUMN IF NOT EXISTS centroid GEOMETRY(POINT, 4326);

ALTER TABLE geography.geo_points
    ADD COLUMN IF NOT EXISTS geom GEOMETRY(POINT, 4326);

ALTER TABLE geography.geo_assets
    ADD COLUMN IF NOT EXISTS geom GEOMETRY(GEOMETRY, 4326);

CREATE INDEX IF NOT EXISTS geo_boundaries_gix
    ON geography.geo_boundaries USING GIST (boundary);

CREATE INDEX IF NOT EXISTS geo_boundaries_centroid_gix
    ON geography.geo_boundaries USING GIST (centroid);

CREATE INDEX IF NOT EXISTS geo_points_geom_gix
    ON geography.geo_points USING GIST (geom);

CREATE INDEX IF NOT EXISTS geo_assets_geom_gix
    ON geography.geo_assets USING GIST (geom);

CREATE INDEX IF NOT EXISTS admin_units_boundary_gix
    ON geography.administrative_units USING GIST (boundary_geom);

-- Backfill PostGIS centroid points from existing latitude/longitude columns
UPDATE geography.administrative_units
SET centroid_geom = ST_SetSRID(ST_MakePoint(centroid_lng, centroid_lat), 4326)
WHERE centroid_lat IS NOT NULL AND centroid_lng IS NOT NULL AND centroid_geom IS NULL;

UPDATE geography.geo_points
SET geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)
WHERE geom IS NULL;
