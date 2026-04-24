# Evidence Folder

This folder contains all compliance evidence artifacts.

## Structure

```
evidence/
├── phase1/    Threat model diagrams and supporting material
├── phase2/    mTLS connection screenshots and logs
├── phase3/    SBOM screenshots and CVE scan results
├── phase4/    OTA signed/rejected firmware demos
└── phase5/    Secure boot and NVS encryption evidence
```

## Naming Convention

```
<phase>/<sequence>_<description>.<ext>

Examples:
  phase2/01_broker_reject_no_cert.png
  phase2/02_esp32_connected_log.png
  phase3/01_sbom_json_structure.png
  phase4/01_ota_rejected_tampered.png
```

## What to Capture

- Screenshots of serial monitor output
- Terminal commands and their output
- Mosquitto broker logs
- OSV scanner output
- Any error/rejection events (these are positive evidence of security controls working)
