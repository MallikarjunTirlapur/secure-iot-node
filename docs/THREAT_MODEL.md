# Threat Model — ESP32 Secure IoT Sensor Node
**Document ID:** TM-ESP32-001
**Version:** 1.0
**Status:** Draft
**Author:** Mallikarjun Tirlapur
**Date:** 25 April 2026
**Review Date:** 25 October 2026 (6-month review cycle)
**Classification:** Public — Portfolio Evidence

---

## 1. Document Purpose

This document defines the threat model for the ESP32 Secure IoT Sensor Node,
a CRA portfolio project demonstrating EU Cyber Resilience Act compliance
for a Class I connected product.

It forms part of the **CRA Technical File (Annex VII)** and is maintained
in accordance with CRA Article 13 (Essential cybersecurity requirements).

---

## 2. System Overview

### 2.1 Product Description

The ESP32 Secure Sensor Node is a WiFi-connected IoT device that reads
temperature and humidity data from a DHT22 sensor and publishes it to
an MQTT broker over a mutually authenticated TLS connection.

**Intended Use:** Indoor environmental monitoring.
**Reasonably Foreseeable Misuse:** Deployment in untrusted networks without firewall; physical access by unauthorised persons.

### 2.2 Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                        UNTRUSTED NETWORK                            │
│                                                                     │
│  ┌─────────────┐    GPIO      ┌───────────────────────────────────┐ │
│  │  DHT22      │──────────────│         ESP32 Node                │ │
│  │  Sensor     │   (Physical  │  ┌─────────────┐  ┌────────────┐ │ │
│  └─────────────┘    boundary) │  │  MQTT Client│  │NVS Storage │ │ │
│                               │  │  (mTLS)     │  │(Encrypted) │ │ │
│                               │  └──────┬──────┘  └────────────┘ │ │
│                               │         │  Flash                  │ │
│                               │  ┌──────┴──────┐                 │ │
│                               │  │  WiFi Stack │                 │ │
│                               └──┤  (TLS 1.3)  ├─────────────────┘ │
│                                  └──────┬──────┘                    │
│                              WiFi/TLS   │                           │
│                         ───────────────►│                           │
│                                  ┌──────┴──────────┐                │
│                                  │  MQTT Broker    │                │
│                                  │  (Mosquitto)    │                │
│                                  │  Port 8883 TLS  │                │
│                                  └─────────────────┘                │
└─────────────────────────────────────────────────────────────────────┘
```

### 2.3 Data Flows

| ID | Flow | Protocol | Transport Security |
|----|------|----------|--------------------|
| DF1 | DHT22 → ESP32 | GPIO (1-Wire) | Physical — no network |
| DF2 | ESP32 → MQTT Broker | MQTT over TCP | TLS 1.3, mTLS |
| DF3 | OTA Server → ESP32 | HTTPS | TLS 1.2+, code signing |

---

## 3. Assets

| Asset | Description | CIA Priority |
|-------|-------------|--------------|
| Device Private Key | Used for mTLS device identity | C:High I:High A:High |
| WiFi Credentials | SSID and password for network access | C:High I:High A:Med |
| CA Certificate | Root of trust for broker verification | C:Low I:High A:High |
| Sensor Data | Temperature/humidity readings | C:Med I:High A:Med |
| Firmware Image | Application binary | C:Low I:High A:High |
| Firmware Signing Key | Signs OTA updates | C:High I:High A:High |

---

## 4. Trust Boundaries

| Boundary | Between | Risk Level |
|----------|---------|------------|
| TB1 | ESP32 ↔ WiFi Network | High — untrusted network |
| TB2 | ESP32 Flash ↔ Physical World | High — extractable with tools |
| TB3 | GPIO ↔ Physical Sensor | Low — physical enclosure assumed |
| TB4 | OTA Server ↔ ESP32 | High — transmission over internet |

---

## 5. STRIDE Threat Table

| ID | Component | Threat | STRIDE | Severity | Proposed Mitigation | CRA Annex I Ref |
|----|-----------|--------|--------|----------|---------------------|-----------------|
| T01 | WiFi Channel | Attacker impersonates the MQTT broker via ARP/DNS poisoning to capture credentials and sensor data | Spoofing | **High** | mTLS — ESP32 pins CA cert and verifies broker identity before connection | Art. 13.1.c |
| T02 | WiFi Channel | Attacker intercepts and modifies MQTT messages to inject false sensor readings | Tampering | **High** | TLS 1.3 integrity protection; mTLS prevents unauthenticated injection | Art. 13.1.d |
| T03 | MQTT Broker | Rogue device denies having published malicious data — no audit trail links message to device | Repudiation | **Medium** | Device CN from mTLS cert ties each message to authenticated identity; broker logs all events | Art. 13.1.f |
| T04 | WiFi Channel | Passive sniffing captures MQTT payloads and device fingerprint | Information Disclosure | **High** | TLS 1.3 encryption; port 1883 disabled | Art. 13.1.d |
| T05 | ESP32 Flash | Physical attacker reads raw flash, extracting private key and WiFi credentials | Information Disclosure | **High** | NVS encryption; Secure Boot V2; device key in encrypted partition | Art. 13.1.d |
| T06 | OTA Mechanism | Attacker delivers malicious firmware via compromised / MITM OTA update channel | Tampering | **Critical** | Signed OTA — signature verified before flash; HTTPS transport; anti-rollback | Art. 13.1.b / 13.1.e |
| T07 | MQTT Broker | Attacker floods broker with connections, denying service to legitimate devices | Denial of Service | **Medium** | `max_connections 10`; rate limiting; ESP32 exponential backoff; watchdog | Art. 13.1 |
| T08 | ESP32 Firmware | Malformed MQTT payload triggers buffer overflow or crash | Denial of Service | **Medium** | Input validation; stack limits; compiler hardening flags; `ESP_ERROR_CHECK` | Art. 13.1 |
| T09 | GPIO / Sensor | Physical voltage manipulation on GPIO 4 injects false readings | Tampering | **Low** | Physical enclosure; range sanity checks on readings; anomaly logging | Art. 13.1 |
| T10 | Source Code / Binary | Hardcoded credentials in firmware exposed via public repo or binary extraction | Information Disclosure | **High** | Credentials in NVS only; `.gitignore` for all keys; NVS encryption | Art. 13.1.f |
| T11 | MQTT Broker ACL | Compromised device subscribes to another device's topic | Elevation of Privilege | **Medium** | Per-device ACL using mTLS CN; publish-only to `sensors/<device-id>/#` | Art. 13.1.f |
| T12 | OTA Mechanism | Attacker replays an older vulnerable firmware version (downgrade attack) | Tampering | **High** | Anti-rollback via `CONFIG_BOOTLOADER_APP_ANTI_ROLLBACK`; security version counter | Art. 13.1.b |

---

## 6. Risk Register

| Risk ID | Threat Ref | Description | Likelihood | Impact | Score | Priority | Phase |
|---------|-----------|-------------|:----------:|:------:|:-----:|----------|-------|
| R01 | T06 | Malicious OTA firmware delivery | 3 | 5 | **15** | 🔴 Critical | Phase 4 |
| R02 | T05 | Flash extraction of private key | 3 | 5 | **15** | 🔴 Critical | Phase 5 |
| R03 | T01 | Broker impersonation / MITM | 3 | 4 | **12** | 🔴 Critical | Phase 2 |
| R04 | T10 | Hardcoded credentials exposure | 4 | 3 | **12** | 🔴 Critical | Phase 2 |
| R05 | T12 | Firmware downgrade attack | 2 | 5 | **10** | 🟠 High | Phase 4 |
| R06 | T04 | Plaintext MQTT sniffing | 3 | 3 | **9** | 🟠 High | Phase 2 |
| R07 | T02 | Message tampering in transit | 2 | 4 | **8** | 🟠 High | Phase 2 |
| R08 | T11 | Rogue device reads other topics | 2 | 3 | **6** | 🟡 Medium | Phase 2 |
| R09 | T07 | Broker DoS via flood | 2 | 3 | **6** | 🟡 Medium | Phase 2 |
| R10 | T08 | Malformed packet crashes ESP32 | 2 | 3 | **6** | 🟡 Medium | Phase 2 |
| R11 | T03 | No device attribution | 2 | 2 | **4** | 🟢 Low | Phase 2 |
| R12 | T09 | Physical GPIO manipulation | 1 | 3 | **3** | 🟢 Low | Accepted |

---

## 7. Mitigation Plan

| Mitigation | Threats Addressed | Implementation | Phase | Status |
|-----------|-------------------|----------------|-------|--------|
| Mutual TLS (mTLS) | T01, T02, T03, T04, T11 | ESP-IDF + Mosquitto mTLS | 2 | Open |
| NVS Encryption | T05, T10 | ESP-IDF NVS enc + no hardcoding | 5 | Open |
| Signed OTA + Anti-rollback | T06, T12 | ESP-IDF OTA signing | 4 | Open |
| Broker ACL | T11 | Mosquitto `use_identity_as_username` + ACL file | 2 | Open |
| Input Validation | T08 | Code review + compiler flags | 2 | Open |
| Connection Rate Limiting | T07 | Mosquitto `max_connections` | 2 | Open |
| Physical Enclosure | T09 | Hardware design | — | Accepted |
| Secure Boot V2 | T05, T06 | ESP-IDF eFuse + signed bootloader | 5 | Open |

---

## 8. CRA Annex I Coverage Summary

| CRA Annex I Requirement | Addressed By | Status |
|------------------------|--------------|--------|
| Art. 13.1.b — No known exploitable vulnerabilities | SBOM + CVE scan (Phase 3) + Signed OTA | Open |
| Art. 13.1.c — Secure by default configuration | mTLS required; no plaintext fallback | Open |
| Art. 13.1.d — Data confidentiality and integrity | TLS 1.3; NVS encryption | Open |
| Art. 13.1.e — Minimal attack surface | Port 1883 disabled; unused peripherals off | Open |
| Art. 13.1.f — Authentication and access control | mTLS device certificates; broker ACL | Open |
| Art. 13.1 — Resilience and DoS protection | Rate limiting; watchdog; input validation | Open |

---

## 9. Document Review Schedule

| Review Trigger | Action |
|----------------|--------|
| Every 6 months | Full STRIDE review; update risk scores |
| New firmware version | Re-assess T06, T12; update mitigation status |
| New CVE affecting dependencies | Re-assess relevant threats; update R01/R02 |
| Change to network topology | Re-assess all DF rows and trust boundaries |

---

*Document maintained under: `docs/phases/PHASE_1_THREAT_MODEL.md`*
*Evidence location: `docs/evidence/phase1/`*
