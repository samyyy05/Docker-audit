#!/usr/bin/env bash
set -euo pipefail

docker compose -p audit-insecure -f compose.insecure.yaml down --remove-orphans || true
docker compose -p audit-secure -f compose.secure.yaml down --remove-orphans || true

echo 'Conteneurs et réseaux Compose arrêtés/supprimés.'
echo 'Les images et rapports sont conservés.'
