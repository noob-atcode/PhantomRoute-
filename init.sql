-- ============================================
-- Dead API Manager - PostgreSQL Schema
-- Auto-runs on first docker-compose up
-- ============================================

-- Enum for route deprecation status
CREATE TYPE route_status_enum AS ENUM ('ACTIVE', 'CANDIDATE_30', 'CANDIDATE_60', 'ZOMBIE_90');

-- ==========================================
-- route_hits: Written by Node.js (Traffic Tracker)
-- ==========================================
CREATE TABLE IF NOT EXISTS route_hits (
    id              UUID PRIMARY KEY,
    route_path      VARCHAR(500) NOT NULL,
    http_method     VARCHAR(10)  NOT NULL,
    service_id      VARCHAR(100) NOT NULL,
    hit_count       BIGINT       NOT NULL DEFAULT 0,
    first_seen      TIMESTAMP    NOT NULL DEFAULT NOW(),
    last_seen       TIMESTAMP    NOT NULL DEFAULT NOW(),
    response_code   INT,

    -- One row per unique route+method+service combination
    CONSTRAINT uq_route UNIQUE (route_path, http_method, service_id)
);

-- Index for the nightly analyzer query (routes by last_seen date)
CREATE INDEX idx_route_hits_last_seen ON route_hits (last_seen);
CREATE INDEX idx_route_hits_service   ON route_hits (service_id);

-- ==========================================
-- route_status: Written by Java (Dead API Analyzer)
-- ==========================================
CREATE TABLE IF NOT EXISTS route_status (
    id              UUID PRIMARY KEY,
    route_hit_id    UUID         NOT NULL REFERENCES route_hits(id) ON DELETE CASCADE,
    status          route_status_enum NOT NULL DEFAULT 'ACTIVE',
    last_analyzed   TIMESTAMP    NOT NULL DEFAULT NOW(),
    owner_team      VARCHAR(100),
    notes           TEXT,

    CONSTRAINT uq_route_status UNIQUE (route_hit_id)
);

CREATE INDEX idx_route_status_status ON route_status (status);

-- ==========================================
-- deprecation_reports: Written by Java (Report Generator)
-- ==========================================
CREATE TABLE IF NOT EXISTS deprecation_reports (
    id              UUID PRIMARY KEY,
    service_id      VARCHAR(100) NOT NULL,
    zombie_count    INT          NOT NULL DEFAULT 0,
    report_json     JSONB,
    pdf_path        VARCHAR(500),
    generated_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    notified        BOOLEAN      NOT NULL DEFAULT FALSE
);

CREATE INDEX idx_reports_service    ON deprecation_reports (service_id);
CREATE INDEX idx_reports_generated  ON deprecation_reports (generated_at DESC);