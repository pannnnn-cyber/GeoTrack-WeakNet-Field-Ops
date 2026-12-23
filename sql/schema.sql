-- GeoTrack Core MySQL 8.0 Schema
-- Enforces weak-network upload idempotency, spatial coordinate validity, and tamper-proof media audit trails.

CREATE TABLE IF NOT EXISTS inspection_records (
    record_id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    client_trace_id     VARCHAR(64)     NOT NULL COMMENT 'Client-generated UUID for weak-net retry idempotency',
    site_code           VARCHAR(32)     NOT NULL,
    inspector_id        VARCHAR(32)     NOT NULL,
    gps_lat             DECIMAL(10, 7)  NOT NULL,
    gps_lng             DECIMAL(10, 7)  NOT NULL,
    gps_accuracy_m      DECIMAL(6, 2)   NOT NULL COMMENT 'Reported GPS horizontal accuracy in meters',
    is_manual_adjusted  TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '1 if manual pin correction used under indoor/weak GPS',
    clock_skew_alert    TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '1 if device clock offset exceeds server tolerance',
    retry_count         SMALLINT        NOT NULL DEFAULT 0,
    sync_latency_ms     INT UNSIGNED    NULL,
    captured_at         DATETIME        NOT NULL,
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_client_trace_id (client_trace_id),
    INDEX idx_site_captured (site_code, captured_at),
    INDEX idx_audit_flags (is_manual_adjusted, clock_skew_alert),
    CONSTRAINT chk_lat_range CHECK (gps_lat BETWEEN -90.0000000 AND 90.0000000),
    CONSTRAINT chk_lng_range CHECK (gps_lng BETWEEN -180.0000000 AND 180.0000000)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS media_sync_logs (
    media_id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    record_id           BIGINT UNSIGNED NOT NULL,
    storage_uri         VARCHAR(255)    NOT NULL,
    client_sha256       CHAR(64)        NOT NULL,
    server_sha256       CHAR(64)        NOT NULL,
    sha256_verified     TINYINT(1)      NOT NULL DEFAULT 0,
    exif_gps_matched    TINYINT(1)      NOT NULL DEFAULT 0,
    file_size_kb        INT UNSIGNED    NOT NULL,
    synced_at           DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_record_id (record_id),
    CONSTRAINT fk_media_record FOREIGN KEY (record_id) REFERENCES inspection_records (record_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
