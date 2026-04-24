# Phase 2 — Secure MQTT over Mutual TLS
**Status:** ⬜ Not Started
**Estimated Time:** 12 hours
**CRA Articles:** Art. 13.1.c (secure by default), Art. 13.1.d (data protection)

---

## Objective

Establish authenticated, encrypted communication between the ESP32 node
and the MQTT broker using Mutual TLS (mTLS). Both the broker and the device
must authenticate each other using certificates.

---

## Pre-requisites

- [ ] OpenSSL 3.x installed (`openssl version`)
- [ ] Mosquitto 2.x installed (`mosquitto -v`)
- [ ] ESP-IDF v5.x installed and sourced
- [ ] ESP32 connected via USB

---

## Step 1 — Generate PKI Certificates

Run from the `pki/` directory:

```bash
chmod +x generate_certs.sh
./generate_certs.sh
```

> Prompt 2.1 in AI_PROMPTS.md will generate this script for you.

**Files created:**
```
pki/
├── ca.key          ← NEVER commit
├── ca.crt          ← Safe to commit
├── broker.key      ← NEVER commit
├── broker.crt      ← Safe to commit
├── esp32_device1.key  ← NEVER commit
└── esp32_device1.crt  ← Safe to commit (embed in firmware)
```

**Verify the chain:**
```bash
openssl verify -CAfile ca.crt broker.crt
openssl verify -CAfile ca.crt esp32_device1.crt
```

---

## Step 2 — Configure Mosquitto Broker

Copy certs to Mosquitto directory:
```bash
sudo mkdir -p /etc/mosquitto/certs
sudo cp pki/ca.crt pki/broker.crt pki/broker.key /etc/mosquitto/certs/
sudo chmod 600 /etc/mosquitto/certs/broker.key
```

Copy config from `broker/mosquitto.conf`:
```bash
sudo cp broker/mosquitto.conf /etc/mosquitto/conf.d/tls.conf
sudo systemctl restart mosquitto
sudo systemctl status mosquitto
```

---

## Step 3 — Test Broker Before Flashing

**Should FAIL (no client cert):**
```bash
mosquitto_sub -h localhost -p 8883 --cafile pki/ca.crt -t "test"
```

**Should SUCCEED (with client cert):**
```bash
mosquitto_sub -h localhost -p 8883 \
  --cafile pki/ca.crt \
  --cert pki/esp32_device1.crt \
  --key pki/esp32_device1.key \
  -t "sensors/#" -v
```

> Screenshot both results → save to `docs/evidence/phase2/`

---

## Step 4 — Build and Flash ESP32 Firmware

```bash
cd firmware/
idf.py set-target esp32
idf.py menuconfig   # Set WiFi SSID/pass if not using NVS
idf.py build
idf.py -p /dev/ttyUSB0 flash monitor
```

**Expected serial output:**
```
I (xxx) MQTT: Connected via mTLS
I (xxx) SENSOR: Publishing: {"device":"esp32-001","temp":24.5,"hum":60.2}
```

---

## Step 5 — Capture Evidence

Save the following to `docs/evidence/phase2/`:
- [ ] `01_broker_reject_no_cert.png` — failed connection attempt
- [ ] `02_esp32_connected_log.png` — serial monitor showing mTLS connect
- [ ] `03_mqtt_data_received.png` — broker receiving sensor data
- [ ] `04_cert_chain_valid.txt` — output of openssl verify commands

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `SSL: X509 cert verify failed` | Broker CN must match IP used in firmware URI |
| Connection timeout on port 8883 | Check `sudo ufw allow 8883` |
| `MQTT_EVENT_ERROR` in serial | Check TLS version mismatch |
| Certificate expired | Regenerate with longer validity |

Use Prompt 2.5 in AI_PROMPTS.md for detailed debug steps.
