# SBOM Directory

This directory contains auto-generated Software Bill of Materials files.

## Files

| File | Format | Description |
|------|--------|-------------|
| `sbom.json` | CycloneDX JSON | Generated per firmware build |
| `osv_scan_results.txt` | Plain text | CVE scan output from OSV Scanner |
| `CVE_NOTES.md` | Markdown | Manual CVE assessment and remediation notes |

## Generation Command

```bash
cd firmware/
idf.py sbom --format cyclonedx --output ../sbom/sbom.json
```

## CVE Scan Command

```bash
osv-scanner --sbom sbom.json 2>&1 | tee osv_scan_results.txt
```

## CRA Compliance Note

- **Art. 15**: SBOM must be maintained and provided to authorities on request
- **Art. 14**: Vulnerabilities identified in SBOM scan must be addressed per CVD policy
- SBOM must be updated with every firmware release
