# Phase 3 — SBOM Generation & CVE Scanning
**Status:** ⬜ Not Started
**Estimated Time:** 3 hours
**CRA Articles:** Art. 14 (vulnerability handling), Art. 15 (SBOM)

---

## Objective

Generate a machine-readable Software Bill of Materials (SBOM) for the ESP32
firmware and run automated CVE scanning against it.

---

## Pre-requisites

- [ ] Phase 2 firmware built successfully (`firmware/build/` exists)
- [ ] Python 3.8+ installed
- [ ] Internet access for OSV Scanner

---

## Step 1 — Install SBOM Tool

```bash
pip install esp-idf-sbom
```

---

## Step 2 — Generate SBOM

```bash
cd firmware/
idf.py sbom --format cyclonedx --output ../sbom/sbom.json
```

**Verify output:**
```bash
cat sbom/sbom.json | python3 -m json.tool | head -40
```

Key fields to check:
- `metadata.component.name` — your project name
- `metadata.component.version` — firmware version
- `components[]` — list of all dependencies (ESP-IDF, mbedTLS, etc.)
- `components[].purl` — package URL for CVE matching

---

## Step 3 — Install OSV Scanner

```bash
# Download OSV Scanner
curl -L https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64 \
  -o osv-scanner
chmod +x osv-scanner
sudo mv osv-scanner /usr/local/bin/
```

---

## Step 4 — Run CVE Scan

```bash
osv-scanner --sbom sbom/sbom.json 2>&1 | tee sbom/osv_scan_results.txt
```

---

## Step 5 — Document Results

If CVEs are found, document them in `sbom/CVE_NOTES.md`:

```markdown
## CVE-XXXX-XXXXX
- **Component:** [component name]
- **Version:** [version]
- **Severity:** [Critical/High/Medium/Low]
- **Description:** [brief description]
- **Impact on this product:** [affected / not affected, explain why]
- **Remediation:** [update to version X / mitigation / accepted risk]
- **Status:** Open / Resolved / Accepted Risk
- **Date Found:** [date]
```

> Use Prompt 3.2 in AI_PROMPTS.md to help interpret results.

---

## Step 6 — Capture Evidence

Save to `docs/evidence/phase3/`:
- [ ] `01_sbom_json_head.png` — screenshot of sbom.json structure
- [ ] `02_osv_scan_results.txt` — raw scan output
- [ ] `03_component_count.txt` — `cat sbom.json | jq '.components | length'`

---

## SBOM Component Count Target

```bash
# Count components in SBOM
cat sbom/sbom.json | python3 -c "import json,sys; d=json.load(sys.stdin); print(f'Components: {len(d[\"components\"])}')"
```

Record count in `docs/CHECKLIST_AND_KPI.md` KPI table.
