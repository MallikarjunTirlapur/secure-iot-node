#!/bin/bash
# generate_certs.sh — PKI Certificate Generation for ESP32 mTLS
# CRA Relevance: Art. 13.1.f — Authentication; Art. 13.1.d — Data protection
#
# USAGE: Run from the pki/ directory
#   chmod +x generate_certs.sh && ./generate_certs.sh
#
# WARNING: Keep all .key files OFFLINE and NEVER commit to git.

set -e

CERTS_DIR="./certs"
BROKER_IP="192.168.1.100"     # <-- Change to your laptop's IP
DEVICE_CN="esp32-device-001"
VALIDITY_CA=3650              # 10 years for root CA
VALIDITY_CERT=365             # 1 year for leaf certs

mkdir -p "$CERTS_DIR"

echo "========================================"
echo " ESP32 CRA PKI Certificate Generator"
echo "========================================"
echo ""

# ── Step 1: Root CA ──────────────────────────────────────────────────────────
echo "[1/4] Generating Root CA..."
openssl genrsa -out "$CERTS_DIR/ca.key" 2048
openssl req -new -x509 \
    -days $VALIDITY_CA \
    -key "$CERTS_DIR/ca.key" \
    -out "$CERTS_DIR/ca.crt" \
    -subj "/C=EU/O=IoT-CRA-Lab/CN=IoT-Root-CA"

echo "      Root CA created: $CERTS_DIR/ca.crt"
echo ""

# ── Step 2: Broker Certificate ────────────────────────────────────────────────
echo "[2/4] Generating Broker Certificate (CN=$BROKER_IP)..."
openssl genrsa -out "$CERTS_DIR/broker.key" 2048
openssl req -new \
    -key "$CERTS_DIR/broker.key" \
    -out "$CERTS_DIR/broker.csr" \
    -subj "/C=EU/O=IoT-CRA-Lab/CN=$BROKER_IP"
openssl x509 -req \
    -days $VALIDITY_CERT \
    -in "$CERTS_DIR/broker.csr" \
    -CA "$CERTS_DIR/ca.crt" \
    -CAkey "$CERTS_DIR/ca.key" \
    -CAcreateserial \
    -out "$CERTS_DIR/broker.crt"

echo "      Broker cert created: $CERTS_DIR/broker.crt"
echo ""

# ── Step 3: Device Certificate ───────────────────────────────────────────────
echo "[3/4] Generating Device Certificate (CN=$DEVICE_CN)..."
openssl genrsa -out "$CERTS_DIR/$DEVICE_CN.key" 2048
openssl req -new \
    -key "$CERTS_DIR/$DEVICE_CN.key" \
    -out "$CERTS_DIR/$DEVICE_CN.csr" \
    -subj "/C=EU/O=IoT-CRA-Lab/CN=$DEVICE_CN"
openssl x509 -req \
    -days $VALIDITY_CERT \
    -in "$CERTS_DIR/$DEVICE_CN.csr" \
    -CA "$CERTS_DIR/ca.crt" \
    -CAkey "$CERTS_DIR/ca.key" \
    -CAcreateserial \
    -out "$CERTS_DIR/$DEVICE_CN.crt"

echo "      Device cert created: $CERTS_DIR/$DEVICE_CN.crt"
echo ""

# ── Step 4: Set Permissions ───────────────────────────────────────────────────
echo "[4/4] Setting file permissions..."
chmod 600 "$CERTS_DIR"/*.key
chmod 644 "$CERTS_DIR"/*.crt

# ── Step 5: Verify Certificate Chain ─────────────────────────────────────────
echo ""
echo "========================================"
echo " Verifying Certificate Chain"
echo "========================================"
openssl verify -CAfile "$CERTS_DIR/ca.crt" "$CERTS_DIR/broker.crt"
openssl verify -CAfile "$CERTS_DIR/ca.crt" "$CERTS_DIR/$DEVICE_CN.crt"

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "========================================"
echo " Certificate Summary"
echo "========================================"
echo ""
echo "Files created in $CERTS_DIR/:"
ls -lh "$CERTS_DIR/"
echo ""
echo "CA Certificate fingerprint:"
openssl x509 -in "$CERTS_DIR/ca.crt" -fingerprint -noout -sha256
echo ""
echo "IMPORTANT:"
echo "  - Copy ca.crt, $DEVICE_CN.crt, $DEVICE_CN.key to firmware/main/certs/"
echo "  - Copy ca.crt, broker.crt, broker.key to /etc/mosquitto/certs/"
echo "  - NEVER commit *.key files to git"
echo ""
echo "Change BROKER_IP in this script if your IP is different: $BROKER_IP"
