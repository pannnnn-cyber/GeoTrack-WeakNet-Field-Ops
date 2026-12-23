-- GeoTrack UAT Data Consistency & Idempotency Audit Queries
-- Executed during UAT sign-off (2026-06) to guarantee zero duplicate rows, zero orphan media, and valid GPS bounds.

-- 1. Idempotency Audit: Verify zero duplicate records under weak-network retries (Expected: 0 rows)
SELECT client_trace_id, COUNT(*) AS dup_cnt
FROM inspection_records
WHERE created_at >= '2026-06-01'
GROUP BY client_trace_id
HAVING COUNT(*) > 1;

-- 2. Referential & Integrity Audit: Detect missing media, failed SHA-256 verification, or out-of-range coordinates (Expected: 0 rows)
SELECT r.record_id, r.site_code, r.gps_lat, r.gps_lng, m.media_id, m.sha256_verified, m.exif_gps_matched
FROM inspection_records r
LEFT JOIN media_sync_logs m ON r.record_id = m.record_id
WHERE m.media_id IS NULL
   OR m.sha256_verified != 1
   OR m.exif_gps_matched != 1
   OR r.gps_lat NOT BETWEEN -90 AND 90
   OR r.gps_lng NOT BETWEEN -180 AND 180;

-- 3. Edge-Case Audit Summary: Review volume of manual GPS corrections & high-retry weak-network uploads
SELECT
    DATE(captured_at) AS inspect_date,
    COUNT(*) AS total_records,
    SUM(is_manual_adjusted) AS manual_gps_adjusted_cnt,
    SUM(CASE WHEN retry_count > 0 THEN 1 ELSE 0 END) AS weak_net_retried_cnt,
    ROUND(AVG(sync_latency_ms), 1) AS avg_sync_latency_ms
FROM inspection_records
WHERE captured_at >= '2026-06-01'
GROUP BY DATE(captured_at)
ORDER BY inspect_date DESC;
