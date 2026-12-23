<div align="center">

# GeoTrack: Weak-Network Mobile Field Inspection & Delivery System

**面向弱网现场巡检的移动端空间数据采集与交付系统 — 产品方案（PRD）、DFX 容错设计、MySQL 校验与 UAT 验收交付包**

[![Role](https://img.shields.io/badge/Role-Product%20%26%20UAT%20Delivery%20Lead-0F172A?style=flat-square)](#)
[![Modules](https://img.shields.io/badge/Core%20PRD%20Modules-5%20Modules-0284C7?style=flat-square)](#)
[![Edge Cases](https://img.shields.io/badge/DFX%20Edge%20Cases-4%20Categories-D97706?style=flat-square)](#)
[![UAT](https://img.shields.io/badge/UAT%20Sign--Off-25%20%2F%2025%20PASS-059669?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-slate?style=flat-square)](LICENSE)

📄 **[点击查看完整 PDF 文档：《GeoTrack PRD 与终端交付排障 SOP 手册》](./docs/GeoTrack_PRD与终端交付排障SOP手册.pdf)**

</div>

---

## 1. End-to-End Offline Queue & Delivery State Machine | 端到端离线队列状态机

Outdoor field inspections and remote site audits suffer from **weak-network packet drops** and **decoupled photo/GPS metadata**. GeoTrack enforces an offline-first state machine backed by idempotent server ingestion:

```mermaid
stateDiagram-v2
    [*] --> CAPTURED : Real-time Camera + EXIF/GPS + SHA-256 Hash
    CAPTURED --> QUEUED : Persist to Local SQLite Queue
    QUEUED --> UPLOADING : 512KB Chunked Upload (Wi-Fi / 4G)
    UPLOADING --> RETRY_WAIT : Network Drop / 5xx (5s / 15s / 60s Backoff)
    RETRY_WAIT --> UPLOADING : Connectivity Restored (Resume from Offset)
    UPLOADING --> VERIFYING : Server SHA-256 & client_trace_id Idempotency Check
    VERIFYING --> SYNCED : MySQL Commit ACK (Safe to Prune Local Cache)
    VERIFYING --> CORRUPTED_ALERT : Hash Mismatch (Block Ingest & Prompt Retake)
    SYNCED --> [*]
```

---

## 2. Five Core PRD Modules & Four Edge-Case DFX Guardrails

| Category | Specification Summary | Verification & Audit Artifact |
| :--- | :--- | :--- |
| **M1–M5 Core Modules** | Offline task prefetch, tamper-proof camera watermark (`EXIF + GPS + SHA-256`), SQLite offline queue, live status bar, structured Excel/PDF reporting | [`docs/GeoTrack_PRD与终端交付排障SOP手册.pdf`](./docs/GeoTrack_PRD与终端交付排障SOP手册.pdf) |
| **Edge Case 1: GPS Drift** | 3-frame Kalman smoothing; `accuracy > 50m` fallback to Wi-Fi/Cell + bounded manual correction (&le;200m) with `is_manual_adjusted=1` audit flag | [`sql/schema.sql`](./sql/schema.sql) |
| **Edge Case 2: Weak-Net Drops** | 512KB chunked resumable upload + exponential backoff + `UNIQUE (client_trace_id)` idempotency preventing duplicate DB rows | [`sql/uat_consistency_checks.sql`](./sql/uat_consistency_checks.sql) |
| **Edge Case 3: Permission Blocks** | Pre-capture permission matrix (Camera / Fine Location / Storage), system settings redirect & `onResume` recheck | [`uat/uat_25_test_cases.csv`](./uat/uat_25_test_cases.csv) |
| **Edge Case 4: Storage Alerts** | Yellow threshold (`<500MB` auto-compression) & Red circuit-breaker (`<100MB` prune `SYNCED`-only cache after server ACK) | [`uat/uat_25_test_cases.csv`](./uat/uat_25_test_cases.csv) |

---

## 3. Repository Structure | 仓库目录

```text
GeoTrack-WeakNet-Field-Ops/
├── docs/
│   └── GeoTrack_PRD与终端交付排障SOP手册.pdf   # 完整 4 页 PRD、DFX、UAT 与一线排障 SOP 手册
├── sql/
│   ├── schema.sql                              # MySQL 8.0 核心表结构（含幂等唯一索引与坐标约束）
│   └── uat_consistency_checks.sql              # UAT 阶段 MySQL 数据一致性与幂等性审计 SQL
├── uat/
│   └── uat_25_test_cases.csv                   # 完整 25 项 UAT 验收测试用例矩阵（GitHub 可直接表格预览）
└── LICENSE
```

---

## Author

**Pan Ziheng (潘子恒)** · B.Sc. Computer Science, Universiti Putra Malaysia (UPM) · `2902010500@qq.com`
