# Phase 1 — Threat Modeling
**Status:** ✅ Done
**Estimated Time:** 4 hours
**CRA Articles:** Art. 13 (Security Requirements)
**Date Started:** 25 April 2026

---

## Objective

Document all security threats against the ESP32 IoT sensor node using the
STRIDE methodology. This forms the foundation of the CRA Technical File.

---

## System Architecture

```
┌─────────────┐    GPIO     ┌──────────────┐   WiFi/TLS   ┌───────────────┐
│  DHT22      │────────────►│   ESP32      │─────────────►│ MQTT Broker   │
│  Sensor     │             │   Node       │              │ (Mosquitto)   │
└─────────────┘             └──────────────┘              └───────────────┘
                                   │                               │
                              Flash Storage                   Dashboard
                             (creds, certs)                (Node-RED/etc.)
```

**Trust Boundaries:**
- ESP32 ↔ Internet/WiFi network (untrusted boundary)
- Flash memory ↔ physical access (physical threat boundary)

---

## Assets to Protect

| Asset | Confidentiality | Integrity | Availability |
|-------|----------------|-----------|--------------|
| WiFi credentials | High | High | Medium |
| Device private key | High | High | High |
| Sensor data | Medium | High | Medium |
| Firmware | Medium | High | High |
| CA certificate | Low | High | Medium |

---

## STRIDE Threat Table

| ID | Component | Threat | STRIDE Category | Severity | Proposed Mitigation | CRA Annex I Ref |
|----|-----------|--------|----------------|----------|---------------------|-----------------|
| T01 | WiFi Channel (ESP32 ↔ Broker) | Attacker impersonates the MQTT broker (fake broker on same network via DNS/ARP poisoning), receiving all sensor data and credentials | **Spoofing** | High | Mutual TLS (mTLS) — ESP32 verifies broker certificate against pinned CA cert before any data exchange | Art. 13.1.c — Secure by default; no unverified connection accepted |
| T02 | WiFi Channel (ESP32 ↔ Broker) | Attacker intercepts and modifies MQTT messages in transit (e.g., injecting false sensor readings to trigger false alarms or suppress real ones) | **Tampering** | High | TLS 1.3 encryption ensures integrity of all data in transit; mTLS prevents unauthenticated injection | Art. 13.1.d — Confidentiality and integrity of data |
| T03 | MQTT Broker | No record of which device published which message, allowing a rogue device or attacker to deny having sent malicious data | **Repudiation** | Medium | Device certificates (CN = device ID) used in mTLS — each message is tied to an authenticated device identity; broker logs all connections with timestamps | Art. 13.1.f — Authentication and access control |
| T04 | WiFi Channel (ESP32 ↔ Broker) | Attacker on same WiFi network captures MQTT traffic via passive sniffing, exposing sensor data and potentially device fingerprint | **Information Disclosure** | High | TLS 1.3 encrypts all MQTT payloads; plaintext port 1883 disabled on broker; no credentials in cleartext | Art. 13.1.d — Protection of data confidentiality |
| T05 | ESP32 Flash Storage | Attacker with physical access to the ESP32 reads raw flash memory, extracting WiFi credentials, device private key, and CA certificate | **Information Disclosure** | High | NVS encryption for credentials; device private key embedded in encrypted flash partition; Secure Boot prevents booting tampered firmware | Art. 13.1.d — Protection of stored data |
| T06 | ESP32 Firmware | Attacker delivers a malicious OTA firmware update (e.g., via a compromised update server or MITM on HTTP OTA), replacing legitimate firmware with backdoored version | **Tampering** | Critical | Signed OTA — firmware image signature verified against trusted public key before flashing; unsigned images rejected; HTTPS-only OTA transport | Art. 13.1.b — No known exploitable vulnerabilities; Art. 13.1.e — Attack surface minimisation |
| T07 | WiFi Channel / Broker | Attacker floods the broker with connection requests or malformed packets, making the broker unavailable and preventing sensor data delivery | **Denial of Service** | Medium | `max_connections 10` on broker; connection rate limiting; ESP32 implements exponential backoff reconnect; watchdog timer ensures device recovery | Art. 13.1 — Resilience against DoS |
| T08 | ESP32 (MQTT client code) | Attacker sends a specially crafted MQTT PUBLISH packet with oversized payload or malformed JSON to crash the ESP32 or trigger a buffer overflow | **Denial of Service** | Medium | Input validation on all received MQTT messages; stack size limits; compiler flags `-Wall -Wstack-usage`; `ESP_ERROR_CHECK` on all critical APIs | Art. 13.1 — Resilience and robustness |
| T09 | DHT22 Sensor Interface (GPIO) | Attacker with physical access applies voltage manipulation to GPIO 4 to inject false sensor readings into the ESP32 (e.g., fake critical temperature) | **Tampering** | Low | Physical security (enclosure); sensor readings sanity-checked against plausible ranges before publishing; anomalies logged | Art. 13.1 — Physical security where applicable |
| T10 | ESP32 (NVS Credentials) | Hardcoded WiFi credentials or API keys in firmware source code are exposed via public GitHub repository or binary extraction | **Information Disclosure** | High | WiFi credentials stored exclusively in NVS (not in source code); `.gitignore` excludes all key and cert files; NVS encryption enabled | Art. 13.1.f — No default/hardcoded credentials |
| T11 | MQTT Broker (Access Control) | A compromised or rogue ESP32 device subscribes to other devices' topics, reading sensor data it should not have access to | **Elevation of Privilege** | Medium | Broker ACL using device CN from mTLS client cert — each device can only publish to `sensors/<device-id>/#`; cross-device subscription blocked | Art. 13.1.f — Least privilege access control |
| T12 | OTA Update Mechanism | Attacker replays an older, vulnerable firmware version via the OTA channel after a patch has been applied (downgrade attack) | **Tampering** | High | Anti-rollback protection via ESP-IDF `CONFIG_BOOTLOADER_APP_ANTI_ROLLBACK`; security version incremented on each release; older images rejected at boot | Art. 13.1.b — Lifecycle security; no regression to insecure versions |

---

## Risk Register

| Risk ID | Description | Likelihood (1–5) | Impact (1–5) | Score | Priority | Owner | Mitigation Status |
|---------|-------------|:----------------:|:------------:|:-----:|----------|-------|-------------------|
| R01 | Malicious OTA firmware delivery (T06) | 3 | 5 | **15** | 🔴 Critical | Developer | Open — Phase 4 |
| R02 | Flash extraction of private key / credentials (T05) | 3 | 5 | **15** | 🔴 Critical | Developer | Open — Phase 5 |
| R03 | Broker impersonation / MITM (T01) | 3 | 4 | **12** | 🔴 Critical | Developer | Open — Phase 2 |
| R04 | Hardcoded credentials exposed in source/binary (T10) | 4 | 3 | **12** | 🔴 Critical | Developer | Open — Phase 2 |
| R05 | Firmware downgrade attack (T12) | 2 | 5 | **10** | 🟠 High | Developer | Open — Phase 4 |
| R06 | Plaintext MQTT traffic sniffed (T04) | 3 | 3 | **9** | 🟠 High | Developer | Open — Phase 2 |
| R07 | Message tampering in transit (T02) | 2 | 4 | **8** | 🟠 High | Developer | Open — Phase 2 |
| R08 | Rogue device reads other device topics (T11) | 2 | 3 | **6** | 🟡 Medium | Developer | Open — Phase 2 |
| R09 | Broker DoS via connection flood (T07) | 2 | 3 | **6** | 🟡 Medium | Operator | Open — Phase 2 |
| R10 | Malformed MQTT packet crashes ESP32 (T08) | 2 | 3 | **6** | 🟡 Medium | Developer | Open — Phase 2 |
| R11 | No device attribution / repudiation (T03) | 2 | 2 | **4** | 🟢 Low | Developer | Open — Phase 2 |
| R12 | Physical GPIO sensor manipulation (T09) | 1 | 3 | **3** | 🟢 Low | Operator | Accepted — physical enclosure |

---

## Checklist

- [x] Architecture diagram reviewed
- [x] All data flows identified (3 flows: GPIO, MQTT/TLS, OTA/HTTPS)
- [x] STRIDE table complete (12 threats across 7 components)
- [x] Risk register complete (12 risks, scored by likelihood × impact)
- [x] Mitigations mapped to CRA articles
- [x] THREAT_MODEL.md written → `docs/THREAT_MODEL.md`

---

## Evidence Files

- `docs/evidence/phase1/` — Save any diagrams or supporting material here
