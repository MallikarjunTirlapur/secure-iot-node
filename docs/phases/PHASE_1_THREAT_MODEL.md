# Phase 1 — Threat Modeling
**Status:** ⬜ Not Started
**Estimated Time:** 4 hours
**CRA Articles:** Art. 13 (Security Requirements)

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

> Fill this in using Prompt 1.1 from AI_PROMPTS.md

| ID | Component | Threat | STRIDE | Severity | Mitigation | CRA Art. |
|----|-----------|--------|--------|----------|-----------|---------|
| T01 | | | | | | |
| T02 | | | | | | |
| T03 | | | | | | |
| T04 | | | | | | |
| T05 | | | | | | |
| T06 | | | | | | |

---

## Risk Register

> Fill this in using Prompt 1.2 from AI_PROMPTS.md

| Risk ID | Description | Likelihood | Impact | Score | Priority | Mitigation |
|---------|-------------|-----------|--------|-------|----------|-----------|
| R01 | | | | | | |

---

## Checklist

- [ ] Architecture diagram reviewed
- [ ] All data flows identified
- [ ] STRIDE table complete (min 6 threats)
- [ ] Risk register complete
- [ ] Mitigations mapped to CRA articles
- [ ] Document reviewed and signed off

---

## Evidence Files

- `docs/evidence/phase1/` — Save any diagrams or supporting material here
