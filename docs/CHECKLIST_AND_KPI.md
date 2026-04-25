# Checklist & KPI Tracker — CRA ESP32 Project
> **FOR PERSONAL REFERENCE ONLY**

---

## Overall Progress

| Phase | Status | Started | Completed | Evidence Saved |
|-------|--------|---------|-----------|---------------|
| Phase 1 — Threat Model | ✅ Done | 25 Apr 2026 | 25 Apr 2026 | docs/THREAT_MODEL.md |
| Phase 2 — Secure MQTT / mTLS | ⬜ Not Started | | | |
| Phase 3 — SBOM + CVE Scan | ⬜ Not Started | | | |
| Phase 4 — Signed OTA | ⬜ Not Started | | | |
| Phase 5 — NVS Enc + Secure Boot | ⬜ Not Started | | | |
| Phase 6 — Evidence Pack | ⬜ Not Started | | | |

> Status values: ⬜ Not Started | 🔵 In Progress | ✅ Done | ❌ Blocked

---

## Phase 1 — Threat Model Checklist

- [x] System architecture diagram drawn
- [x] Data Flow Diagram (DFD) created showing all data paths
- [x] STRIDE table completed — 12 threats identified
- [x] Risk register created (likelihood × impact) — 12 risks scored
- [x] Mitigations mapped to each threat
- [x] `THREAT_MODEL.md` written and saved → `docs/THREAT_MODEL.md`
- [x] Reviewed against CRA Annex I requirements

**Exit Criteria:** STRIDE table has minimum 6 threats documented with mitigations.

---

## Phase 2 — Secure MQTT / mTLS Checklist

### PKI Setup
- [ ] CA key and certificate generated (`ca.key`, `ca.crt`)
- [ ] Broker certificate signed by CA
- [ ] Device certificate generated and signed by CA per device
- [ ] `generate_certs.sh` script saved in `pki/`
- [ ] Private keys added to `.gitignore` — VERIFIED not committed

### Broker Setup
- [ ] Mosquitto installed and running
- [ ] TLS listener on port 8883 configured
- [ ] `require_certificate true` set
- [ ] `tls_version tlsv1.3` enforced
- [ ] Broker tested: plain MQTT on 1883 rejected

### Firmware
- [ ] ESP-IDF project created
- [ ] Certs embedded as binary data in firmware
- [ ] MQTT client initialised with mTLS config
- [ ] DHT22 sensor reading code working
- [ ] JSON payload published to `sensors/esp32-001/data`
- [ ] Firmware flashes and connects successfully

### Evidence
- [ ] Screenshot: ESP32 connects successfully (serial monitor log)
- [ ] Screenshot: Connection WITHOUT client cert is rejected
- [ ] Screenshot: MQTT message received on broker with correct payload
- [ ] Saved to `docs/evidence/phase2/`

**Exit Criteria:** ESP32 publishes data; unauthenticated client is rejected.

---

## Phase 3 — SBOM & CVE Scan Checklist

- [ ] `esp-idf-sbom` installed via pip
- [ ] SBOM generated in CycloneDX JSON format
- [ ] SBOM saved to `sbom/sbom.json`
- [ ] SBOM manually reviewed — all major components listed
- [ ] OSV Scanner installed
- [ ] OSV scan run against `sbom.json`
- [ ] Scan results saved to `sbom/osv_scan_results.txt`
- [ ] Any CVEs documented in `sbom/CVE_NOTES.md`
- [ ] SBOM component count recorded (see KPIs below)

**Exit Criteria:** SBOM generated; CVE scan completed; results documented.

---

## Phase 4 — Signed OTA Checklist

- [ ] OTA partition table configured (two app partitions)
- [ ] Code signing key generated (`ota_signing_key.pem`)
- [ ] `CONFIG_SECURE_SIGNED_APPS_NO_SECURE_BOOT` enabled
- [ ] OTA update server running (simple Python HTTPS server)
- [ ] Legitimate signed firmware: OTA applies successfully
- [ ] Tampered unsigned firmware: OTA rejected — evidence saved
- [ ] Version anti-rollback tested
- [ ] Evidence saved to `docs/evidence/phase4/`

**Exit Criteria:** Signed OTA accepted; unsigned OTA rejected with log proof.

---

## Phase 5 — NVS Encryption + Secure Boot Checklist

> ⚠️ Use a dedicated test ESP32 for eFuse burning — action is IRREVERSIBLE

### NVS Encryption
- [ ] NVS encryption keys generated
- [ ] Keys stored in encrypted NVS partition
- [ ] WiFi credentials stored in NVS (not hardcoded)
- [ ] Device functions correctly with NVS encryption enabled

### Secure Boot V2
- [ ] Secure Boot V2 selected in `menuconfig`
- [ ] Signing key generated and stored OFFLINE
- [ ] Bootloader signed and flashed
- [ ] Application binary signed
- [ ] Device boots successfully with signed images
- [ ] Tampered bootloader: device rejects — evidence saved

**Exit Criteria:** Device boots only with valid signed images.

---

## Phase 6 — Evidence Pack / Technical File Checklist

- [ ] All phase evidence collected in `docs/evidence/`
- [ ] SBOM finalized and versioned
- [ ] Threat Model document finalized
- [ ] `SECURITY_CONTROLS.md` written mapping each control to CRA article
- [ ] Draft Technical File completed (`docs/templates/TECHNICAL_FILE.md`)
- [ ] Gap analysis template filled (`docs/templates/GAP_ANALYSIS.md`)
- [ ] README updated and reviewed
- [ ] GitHub repo created and pushed
- [ ] `SECURITY.md` / `security.txt` added

**Exit Criteria:** Portfolio-ready repo with all 6 artifact types.

---

## KPI Tracker

These KPIs demonstrate CRA maturity. Update as you progress.

| KPI | Target | Current | Notes |
|-----|--------|---------|-------|
| Threats identified (STRIDE) | ≥ 8 | **12** | Phase 1 complete |
| Threats with mitigations | 100% | **100%** | All 12 threats have mitigations |
| TLS version enforced | TLS 1.3 | — | Phase 2 |
| SBOM component count | Documented | 0 | |
| Known CVEs in SBOM | 0 critical | — | |
| OTA signature: rejection rate | 100% on tampered | — | |
| Authentication: unauthenticated rejections | 100% | — | |
| Phases documented with evidence | 6/6 | 0/6 | |
| CRA Annex I controls addressed | ≥ 8 | **6 identified** | Mitigation pending Phase 2–5 |
| Time to detect tampered firmware (OTA) | < 5 sec | — | |

---

## Lessons Learned Log

> Fill this in as you work — valuable for consulting engagements.

| Date | Phase | Issue Encountered | Resolution | CRA Insight |
|------|-------|-------------------|------------|-------------|
| | | | | |

---

## CRA Annex I Controls Coverage

| Annex I Requirement | Implemented | Evidence File |
|--------------------|-------------|---------------|
| No known exploitable vulnerabilities at launch | ☐ | sbom/osv_scan_results.txt |
| Secure by default configuration | ☐ | docs/evidence/phase2/ |
| Authentication / access control | ☐ | docs/evidence/phase2/ |
| Protection of data confidentiality | ☐ | docs/evidence/phase2/ |
| Protection of data integrity | ☐ | docs/evidence/phase4/ |
| Minimised attack surface | ☐ | docs/THREAT_MODEL.md |
| Resilience against DoS | ☐ | docs/THREAT_MODEL.md |
| Limited privilege | ☐ | docs/SECURITY_CONTROLS.md |
| Secure update mechanism | ☐ | docs/evidence/phase4/ |
| SBOM available | ☐ | sbom/sbom.json |
