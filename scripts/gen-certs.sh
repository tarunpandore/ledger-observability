#!/usr/bin/env bash
set -euo pipefail

CERT_DIR="nginx/certs"
mkdir -p "$CERT_DIR"

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "${CERT_DIR}/server.key" \
  -out "${CERT_DIR}/server.crt" \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,DNS:nginx,IP:127.0.0.1"

echo "Generated self-signed TLS cert in ${CERT_DIR}/"
