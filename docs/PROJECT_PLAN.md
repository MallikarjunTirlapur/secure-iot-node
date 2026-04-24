# Project Plan — CRA-Compliant ESP32 Secure IoT Node
> **FOR PERSONAL REFERENCE ONLY — Not for public repo**

---

## Project Goal

Demonstrate EU Cyber Resilience Act (CRA) compliance controls on an ESP32
IoT sensor node, producing tangible portfolio artifacts usable in a CRA
consulting practice.

---

## Timeline Overview

```
Week 1  ─── Phase 1: Threat Model
         ── Phase 2: Secure MQTT / mTLS
         ── Phase 3: SBOM + CVE Scan

Week 2  ─── Phase 4: Signed OTA Updates
         ── Phase 5: NVS Encryption + Secure Boot
         ── Phase 6: Final Documentation + Evidence Pack
```

---

## Phase Summary

### Phase 1 — Threat Modeling (Day 1–2)
**Goal:** Document all threats against the system using STRIDE methodology.
**Output:** `docs/phases/PHASE_1_THREAT_MODEL.md`, `THREAT_MODEL.md`
**CRA Articles:** Art. 13 (security requirements)
**Effort:** ~4 hours
**Dependencies:** None

### Phase 2 — Secure MQTT over Mutual TLS (Day 2–5)
**Goal:** ESP32 communicates with Mosquitto broker using mTLS.
**Output:** Working firmware, broker config, test evidence screenshots
**CRA Articles:** Art. 13.1.c, 13.1.d (secure communication, data protection)
**Effort:** ~12 hours (cert setup + firmware + testing)
**Dependencies:** ESP-IDF installed, Mosquitto installed

### Phase 3 — SBOM Generation & CVE Scanning (Day 5–6)
**Goal:** Generate a CycloneDX SBOM and run automated CVE checks.
**Output:** `sbom/sbom.json`, `sbom/osv_scan_results.txt`
**CRA Articles:** Art. 14, Art. 15 (vulnerability handling, SBOM)
**Effort:** ~3 hours
**Dependencies:** Phase 2 firmware complete, `esp-idf-sbom` installed

### Phase 4 — Signed OTA Updates (Day 8–10) [Week 2]
**Goal:** OTA firmware update verified by signature before applying.
**Output:** Signed firmware demo, rejected tampered update evidence
**CRA Articles:** Art. 13.1.b (no exploitable vulnerabilities over lifecycle)
**Effort:** ~10 hours
**Dependencies:** Phase 2 complete

### Phase 5 — NVS Encryption + Secure Boot (Day 10–13) [Week 2]
**Goal:** Device credentials encrypted in flash; boot chain authenticated.
**Output:** Secure boot config, NVS encryption demo
**CRA Articles:** Art. 13.1.d (protection of data in storage)
**Effort:** ~8 hours (irreversible eFuse ops — needs careful testing)
**Dependencies:** Separate test ESP32 recommended for eFuse burning

### Phase 6 — Evidence Pack + Technical File (Day 13–14) [Week 2]
**Goal:** Compile all artifacts into a CRA conformity documentation pack.
**Output:** Evidence folder, draft Technical File, gap analysis
**CRA Articles:** Art. 13, 14, 15 + Annex VII (Technical File)
**Effort:** ~6 hours
**Dependencies:** All phases complete

---

## Hardware Required

| Item | Purpose | Status |
|------|---------|--------|
| ESP32 DevKit | Main node | ☐ |
| DHT22 sensor | Sensor data source | ☐ |
| Laptop/PC | MQTT broker host | ☐ |
| 2nd ESP32 (optional) | Secure boot testing (eFuse burn safety) | ☐ |

---

## Software Stack

| Tool | Version | Purpose |
|------|---------|---------|
| ESP-IDF | v5.x | Firmware framework |
| Mosquitto | 2.x | MQTT broker with TLS |
| OpenSSL | 3.x | Certificate generation |
| esp-idf-sbom | latest | SBOM generation |
| OSV Scanner | latest | CVE scanning |
| Node-RED / Grafana | optional | Dashboard visualization |

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| eFuse burn bricks device | Low | High | Use 2nd ESP32 for Secure Boot phase |
| Self-signed cert TLS issues | Medium | Medium | Test with openssl s_client first |
| CVE in ESP-IDF component | Medium | Low | Document, don't block — shows CVD process |
| Certificate expiry in demo | Low | Low | Set 365-day certs, document renewal process |

---

## Resources

- CRA Full Text: https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32024R2847
- ESP-IDF Security Guide: https://docs.espressif.com/projects/esp-idf/en/latest/esp32/security/index.html
- ETSI EN 303 645: https://www.etsi.org/deliver/etsi_en/303600_303699/303645/
- IEC 62443-4-2 (IoT Security Level): (requires purchase)
- SPDX/CycloneDX SBOM spec: https://cyclonedx.org/specification/overview/
