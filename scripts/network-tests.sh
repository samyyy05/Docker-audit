#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-audit-secure}"
FILE="${2:-compose.secure.yaml}"

compose=(docker compose -p "$PROJECT" -f "$FILE")

echo 'Test du réseau autorisé : un HTTP 200 est attendu.'
if "${compose[@]}" run --rm probe-allowed; then
  echo '[PASS] Le réseau autorisé atteint le service.'
else
  echo '[FAIL] Le réseau autorisé ne peut pas atteindre le service.'
  exit 1
fi

echo 'Test du réseau non autorisé : un échec de résolution/connexion est attendu.'
if "${compose[@]}" run --rm probe-denied; then
  echo '[FAIL] Le réseau non autorisé a atteint le service.'
  exit 1
else
  echo '[PASS] Le réseau non autorisé ne peut pas atteindre le service.'
fi
