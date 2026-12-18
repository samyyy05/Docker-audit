#!/usr/bin/env bash
set -euo pipefail

fail=0
check_cmd() {
  local cmd="$1"
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '[OK] %s: %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf '[MANQUANT] %s\n' "$cmd"
    fail=1
  fi
}

check_cmd docker
check_cmd git
check_cmd trivy

if command -v docker >/dev/null 2>&1; then
  if docker compose version; then :; else printf '[ERREUR] Docker Compose v2 indisponible\n'; fail=1; fi
  if docker info >/dev/null 2>&1; then
    echo '[OK] Le moteur Docker répond.'
  else
    echo '[ERREUR] Le moteur Docker ne répond pas. Démarrer Docker Desktop et activer WSL Integration.'
    fail=1
  fi
fi

if [[ $fail -ne 0 ]]; then
  echo 'Pré-requis incomplets : corrigez les éléments signalés.'
  exit 1
fi

echo 'Pré-requis détectés.'
