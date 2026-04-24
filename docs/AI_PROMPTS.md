# AI Copilot Prompts — CRA ESP32 Project
> **FOR PERSONAL REFERENCE ONLY**
> Use these prompts in GitHub Copilot Chat (VS Code), Claude, or ChatGPT.
> Paste the prompt exactly, then follow up with specific questions.

---

## How to Use This File

1. Open **GitHub Copilot Chat** in VS Code (`Ctrl + Shift + I`)
2. Copy the prompt block for your current task
3. Paste it and hit Enter
4. Use the **follow-up prompts** in the same chat thread

For code generation, open the relevant file first so Copilot has context.

---

---

# PHASE 1 — Threat Modeling

---

## Prompt 1.1 — Generate STRIDE Threat Model

```
I am building a CRA (EU Cyber Resilience Act) compliant ESP32 IoT sensor node.

System architecture:
- DHT22 sensor connected to ESP32 via GPIO
- ESP32 publishes sensor data to Mosquitto MQTT broker over WiFi
- MQTT broker runs on a local laptop
- Data flows: Sensor → ESP32 → WiFi → MQTT Broker

Using the STRIDE threat modeling methodology, identify all threats for this system.
For each threat provide:
1. Component affected
2. STRIDE category (Spoofing, Tampering, Repudiation, Info Disclosure, DoS, EoP)
3. Threat description
4. Severity (High/Medium/Low)
5. Proposed mitigation
6. CRA Annex I article reference

Format as a markdown table.
```

---

## Prompt 1.2 — Generate Risk Register

```
Based on this STRIDE threat model for an ESP32 MQTT IoT node: [paste your STRIDE table]

Generate a risk register with:
- Risk ID
- Description
- Likelihood (1-5)
- Impact (1-5)
- Risk Score (Likelihood × Impact)
- Priority (Critical/High/Medium/Low based on score)
- Owner (Developer/Operator/User)
- Mitigation status (Open/In Progress/Closed)

Format as a markdown table, sorted by Risk Score descending.
```

---

## Prompt 1.3 — Write THREAT_MODEL.md Document

```
I am writing a CRA-compliant threat model document for an ESP32 IoT sensor node.

The document should follow this structure:
1. Document metadata (version, date, author, status)
2. System overview with text-based architecture diagram
3. Assets (what we are protecting)
4. Trust boundaries
5. STRIDE threat table (I will paste mine below)
6. Risk register
7. Mitigation plan
8. Document review schedule

Generate a complete, professional THREAT_MODEL.md in markdown format.
Tone should be formal — suitable for inclusion in a CRA Technical File.
```

---

---

# PHASE 2 — Secure MQTT / mTLS

---

## Prompt 2.1 — Certificate Generation Script

```
Write a bash script `generate_certs.sh` for creating a PKI for an ESP32 IoT mTLS setup.

Requirements:
- Create a root CA (RSA 2048, valid 3650 days)
- Create a broker certificate signed by the CA (CN = 192.168.1.100)
- Create a device certificate for ESP32 signed by the CA (CN = esp32-device-001)
- All certs and keys saved to ./certs/ directory
- Private keys: 600 permissions
- Certificates: 644 permissions
- Print a summary at the end showing what was created
- Add comments explaining each step
- DO NOT use passwords on private keys (for embedded use)

Use OpenSSL 3.x syntax. Output as a complete bash script.
```

---

## Prompt 2.2 — Mosquitto TLS Configuration

```
Generate a complete Mosquitto MQTT broker configuration file `mosquitto.conf` with:
- TLS listener on port 8883 only (no plaintext 1883)
- Mutual TLS (require_certificate true)
- TLS version: TLSv1.3 only
- CA, cert, and key file paths pointing to ./certs/
- Max connections: 10
- Log level: all (for evidence capture)
- Persistence disabled (for simplicity)
- Comments explaining each security-relevant setting with the CRA rationale

Also provide the command to test the broker with mosquitto_sub showing:
1. A FAILING test (no client cert — should be rejected)
2. A PASSING test (with valid client cert)
```

---

## Prompt 2.3 — ESP-IDF mTLS MQTT Firmware

```
I am using ESP-IDF v5.x. Generate a complete ESP32 firmware for a CRA-compliant IoT sensor node.

Requirements:
- Read DHT22 sensor on GPIO 4 (use idf-component-manager DHT library)
- Connect to WiFi (credentials from NVS, not hardcoded)
- Connect to MQTT broker using mutual TLS (mTLS)
- Embed CA cert, device cert, device key as binary data using CMake target_add_binary_data
- Publish sensor readings every 5 seconds to topic: sensors/esp32-001/data
- JSON payload: {"device":"esp32-001","temp":xx.x,"hum":xx.x,"ts":unix_timestamp}
- Log connection events, errors, and publish results via ESP_LOGI
- Handle reconnection if WiFi or MQTT drops
- Use ESP_ERROR_CHECK for all critical operations

Provide:
1. main/main.c (complete)
2. main/CMakeLists.txt
3. CMakeLists.txt (top level)
4. partitions.csv if needed

Add comments on CRA-relevant security decisions.
```

---

## Prompt 2.4 — WiFi Credentials via NVS (No Hardcoding)

```
Show me how to store and retrieve WiFi SSID and password from ESP32 NVS (Non-Volatile Storage)
using ESP-IDF v5.x, so credentials are never hardcoded in firmware source code.

Provide:
1. A one-time provisioning function that writes credentials to NVS
2. A function that reads them back at boot
3. How to call the provisioning function once via serial monitor command
4. Instructions for the CMakeLists.txt idf_component_register

Explain why hardcoded credentials violate CRA Annex I Art. 13.1.f (authentication).
```

---

## Prompt 2.5 — Debug TLS Connection Issues

```
My ESP32 is failing to connect to my Mosquitto broker over mTLS.

Error from ESP32 serial: [paste your error here]

My setup:
- ESP-IDF v5.x
- Mosquitto 2.x on Ubuntu
- Self-signed CA, broker cert, device cert
- Broker IP: 192.168.1.100, port 8883

Walk me through diagnosing this step by step. Check:
1. Certificate chain validity (give me the openssl commands)
2. Common CN mismatch issues
3. Mosquitto log interpretation
4. ESP-IDF TLS debug enable flag
5. Firewall / port issues
```

---

---

# PHASE 3 — SBOM & CVE Scanning

---

## Prompt 3.1 — Generate and Understand SBOM

```
I have an ESP-IDF v5.x project. Help me generate a CycloneDX format SBOM.

Provide:
1. The exact pip install command for esp-idf-sbom
2. The idf.py command to generate the SBOM
3. How to validate the output JSON is valid CycloneDX
4. What the key SBOM fields mean (name, version, purl, licenses, hashes)
5. How the SBOM satisfies CRA Article 15

Also explain the difference between SPDX and CycloneDX and which is better for CRA compliance.
```

---

## Prompt 3.2 — Run CVE Scan and Interpret Results

```
I have a CycloneDX SBOM at sbom/sbom.json for my ESP32 project.

Walk me through:
1. Installing OSV Scanner on Ubuntu
2. Running a scan against my SBOM
3. Interpreting the output — what do the severity levels mean?
4. How to document a found CVE for CRA Article 14 compliance
5. Writing a CVE_NOTES.md that documents: CVE ID, component, severity, 
   whether it affects my specific use case, and remediation plan

Generate a template CVE_NOTES.md I can fill in.
```

---

## Prompt 3.3 — Write SBOM Component List Explanation

```
For my CRA portfolio documentation, write a short explanation (2 paragraphs) of:
1. What a Software Bill of Materials (SBOM) is in the context of CRA Article 15
2. Why it matters for vulnerability management across the product lifecycle
3. How the SBOM supports the manufacturer's duty under Art. 14 vulnerability handling

Tone: Professional, suitable for a CRA Technical File appendix.
```

---

---

# PHASE 4 — Signed OTA Updates

---

## Prompt 4.1 — OTA Partition Table Design

```
I am implementing CRA-compliant OTA for an ESP32 using ESP-IDF v5.x.

Design a partition table (partitions.csv) with:
- Two OTA app partitions (ota_0, ota_1) for A/B updates
- Factory partition (optional)
- NVS partition
- OTA data partition

Also explain:
1. Which partition ESP32 boots from after OTA
2. How rollback works in ESP-IDF boot
3. The CMakeLists.txt config to use the custom partitions.csv
4. How this architecture satisfies CRA Art. 13.1.b (secure updates)
```

---

## Prompt 4.2 — Signed OTA Firmware Update Implementation

```
Using ESP-IDF v5.x, implement secure OTA firmware updates with code signing.

Requirements:
- Enable CONFIG_SECURE_SIGNED_APPS_NO_SECURE_BOOT (app signing without secure boot)
- RSA-PSS 3072-bit signing key
- OTA image fetched via HTTPS from a local Python server
- Before applying: verify signature, verify version is newer than current
- On success: set boot partition and restart
- On failure: log error, keep current firmware, report to MQTT broker

Provide:
1. sdkconfig changes needed
2. Key generation commands
3. Signing command for the firmware binary
4. main/ota_update.c (complete OTA handler)
5. Simple Python HTTPS OTA server script (server.py)
6. How to simulate a tampered binary and show rejection

Add inline comments explaining each CRA-relevant decision.
```

---

## Prompt 4.3 — Anti-Rollback Implementation

```
Explain and implement anti-rollback protection in ESP-IDF v5.x OTA.

Cover:
1. What anti-rollback is and why it matters for CRA (downgrade attacks)
2. CONFIG_BOOTLOADER_APP_ANTI_ROLLBACK and CONFIG_BOOTLOADER_APP_SEC_VER
3. How to increment the security version in firmware
4. What happens when an older version is pushed via OTA
5. Demo: show command to attempt rollback and the expected rejection log

Reference CRA Annex I and explain which requirement this satisfies.
```

---

---

# PHASE 5 — NVS Encryption & Secure Boot

---

## Prompt 5.1 — NVS Encryption Setup

```
Walk me through enabling NVS (Non-Volatile Storage) encryption on ESP32 using ESP-IDF v5.x.

Cover:
1. What NVS encryption protects (threat it mitigates)
2. menuconfig settings required
3. How NVS encryption keys are generated and stored
4. How to verify encryption is working (esptool readflash + confirm unreadable)
5. Impact on performance
6. CRA Article it satisfies

Provide step-by-step commands for Ubuntu.
```

---

## Prompt 5.2 — Secure Boot V2 Setup (CAREFUL — eFuse)

```
⚠️ I understand Secure Boot V2 eFuse burning is IRREVERSIBLE.
I will use a dedicated test ESP32 (not my main development board).

Walk me through enabling ESP32 Secure Boot V2 in ESP-IDF v5.x:

1. Pre-requisites and safety checklist before burning eFuses
2. menuconfig settings (CONFIG_SECURE_BOOT_V2_ENABLED, etc.)
3. Signing key generation (RSA-3072)
4. Building and flashing signed bootloader
5. Burning the public key digest to eFuse (exact espsecure.py command)
6. Verifying boot works with signed app
7. Testing: what happens if you flash an unsigned binary
8. How to save the signing key securely (simulate offline HSM procedure)
9. CRA Annex I requirement this addresses

Format as a numbered checklist I can follow step by step.
```

---

---

# PHASE 6 — Documentation & Technical File

---

## Prompt 6.1 — Write SECURITY_CONTROLS.md

```
I have completed the following security controls on my ESP32 IoT node:
- Mutual TLS for MQTT communication (Phase 2)
- SBOM generated in CycloneDX format (Phase 3)
- CVE scan with OSV Scanner (Phase 3)
- Signed OTA with anti-rollback (Phase 4)
- NVS encryption for credential storage (Phase 5)
- Secure Boot V2 (Phase 5)
- Threat model with STRIDE methodology (Phase 1)

Write a professional SECURITY_CONTROLS.md document that:
1. Lists each control
2. Maps it to the specific CRA Annex I article
3. Describes the implementation evidence (file/screenshot reference)
4. Notes any residual risk

Format suitable for inclusion in a CRA Technical File.
```

---

## Prompt 6.2 — Draft CRA Technical File

```
Generate a draft CRA Technical File (per CRA Annex VII) for my ESP32 IoT sensor node product.

Product details:
- Name: ESP32 Secure Sensor Node
- Version: 1.0.0
- Category: IoT connected product (Class I)
- Intended use: Environmental monitoring (temperature and humidity)
- Connectivity: WiFi, MQTT over TLS

The Technical File should include sections for:
1. Product description
2. Intended use and reasonably foreseeable misuse
3. Product category and CRA classification
4. List of security properties (with evidence references)
5. Identified cybersecurity risks and mitigations
6. Standards applied (ETSI EN 303 645, IEC 62443-4-2, etc.)
7. SBOM reference
8. Vulnerability handling process reference
9. Testing and evaluation summary
10. Declaration of conformity statement

Format as a professional Word-ready markdown document.
Tone: Formal, regulatory-compliant.
```

---

## Prompt 6.3 — Write CVD Policy & security.txt

```
Write a Coordinated Vulnerability Disclosure (CVD) policy for my ESP32 IoT sensor product.

Include:
1. Scope of the policy
2. How to report a vulnerability (contact method)
3. Acknowledgement timeline (CRA requires 24h acknowledgement)
4. Disclosure timeline (90-day standard, CRA Art. 14)
5. What the vendor commits to (patch, notify, publish advisory)
6. Safe harbor statement for good-faith researchers
7. Out-of-scope items

Also generate a `security.txt` file (RFC 9116 format) to be served from the device's
web endpoint or hosted on the GitHub repo at /.well-known/security.txt.

Reference CRA Article 14 in the document.
```

---

## Prompt 6.4 — Generate CRA Gap Analysis Template

```
I am a CRA consultant. Generate a CRA Gap Analysis template in markdown table format
for an IoT product manufacturer (Class I product under CRA).

For each CRA Annex I essential requirement:
- Requirement ID and description
- Current state options: Compliant / Partially Compliant / Non-Compliant / Not Applicable
- Evidence column
- Gap description column
- Recommended action column
- Priority (Critical / High / Medium / Low)
- Effort estimate (days)

Include all requirements from CRA Annex I Part I (security requirements)
and Part II (vulnerability handling requirements).

This template will be used in CRA consulting engagements with clients.
```

---

---

# GENERAL — GitHub & Portfolio

---

## Prompt G.1 — Create Meaningful Git Commit Messages

```
I am committing my CRA-compliant ESP32 project to GitHub.
My changes include: [describe what you did, e.g., "added mTLS MQTT firmware and Mosquitto config"]

Write meaningful git commit messages using Conventional Commits format:
- feat: for new features
- docs: for documentation
- security: for security-related changes
- fix: for bug fixes
- test: for test evidence

Generate 3-5 commit messages for logically grouping my changes.
```

---

## Prompt G.2 — Write GitHub Issue for a Found CVE

```
OSV Scanner found CVE-XXXX-XXXXX in component [component name] version [version]
in my ESP32 SBOM.

Severity: [High/Medium/Low]
Description: [paste CVE description]

Write a GitHub Issue in my repo documenting this vulnerability following
CRA Article 14 vulnerability handling process. Include:
1. Issue title
2. Description
3. Affected component
4. Severity
5. Impact assessment for my specific use case
6. Proposed fix / workaround
7. Status tracking checkboxes
8. Labels to apply (vulnerability, cra-compliance)
```

---

## Tips for Best Results with GitHub Copilot

- **Open the relevant file** before prompting — Copilot uses it as context
- **Use `@workspace`** to ask about your whole project: `@workspace explain the security architecture`
- **Use `#file`** to reference specific files: `explain the security config in #file:broker/mosquitto.conf`
- **Use `/explain`** on selected code to understand what a block does
- **Use `/fix`** on error messages in terminal output
- **Iterate** — after getting a response, ask follow-ups in the same thread

---
*Last Updated: April 2026*
