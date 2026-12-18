#!/usr/bin/env bash
set -euo pipefail

C="${1:-audit-demo-secure}"
docker inspect "$C" >/dev/null
fail=0
pass() { printf '[PASS] %s\n' "$1"; }
fail_check() { printf '[FAIL] %s\n' "$1"; fail=1; }

uid="$(docker exec "$C" python -c 'import os; print(os.getuid())')"
if [[ "$uid" != "0" ]]; then pass "Processus non-root (UID=$uid)"; else fail_check 'Le processus fonctionne en root'; fi

priv="$(docker inspect -f '{{.HostConfig.Privileged}}' "$C")"
if [[ "$priv" == "false" ]]; then pass 'Mode privileged désactivé'; else fail_check 'Mode privileged activé'; fi

ro="$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' "$C")"
if [[ "$ro" == "true" ]]; then pass 'Système de fichiers racine en lecture seule'; else fail_check 'Root filesystem non read-only'; fi

capdrop="$(docker inspect -f '{{json .HostConfig.CapDrop}}' "$C")"
if [[ "$capdrop" == *ALL* ]]; then pass 'Toutes les capacités Linux sont supprimées'; else fail_check "CapDrop ne contient pas ALL ($capdrop)"; fi

capadd="$(docker inspect -f '{{json .HostConfig.CapAdd}}' "$C")"
if [[ -z "$capadd" || "$capadd" == "null" || "$capadd" == "[]" || "$capadd" == "<no value>" ]]; then pass 'Aucune capacité supplémentaire'; else fail_check "Capacités ajoutées : $capadd"; fi

security="$(docker inspect -f '{{json .HostConfig.SecurityOpt}}' "$C")"
if [[ "$security" == *no-new-privileges:true* ]]; then pass 'no-new-privileges activé'; else fail_check 'no-new-privileges absent'; fi

mounts="$(docker inspect -f '{{range .Mounts}}{{.Source}} -> {{.Destination}} {{end}}' "$C")"
if [[ "$mounts" != *docker.sock* ]]; then pass 'Socket Docker non monté dans l’application'; else fail_check 'Socket Docker monté'; fi

ports="$(docker inspect -f '{{json .HostConfig.PortBindings}}' "$C")"
if [[ "$ports" == *127.0.0.1* ]]; then pass 'Port publié uniquement sur loopback'; else fail_check "Port publié trop largement : $ports"; fi

memory="$(docker inspect -f '{{.HostConfig.Memory}}' "$C")"
pids="$(docker inspect -f '{{.HostConfig.PidsLimit}}' "$C")"
nanocpus="$(docker inspect -f '{{.HostConfig.NanoCpus}}' "$C")"
if [[ "$memory" -gt 0 ]]; then pass "Limite mémoire configurée ($memory octets)"; else fail_check 'Limite mémoire absente'; fi
if [[ "$pids" -gt 0 ]]; then pass "Limite PID configurée ($pids)"; else fail_check 'Limite PID absente'; fi
if [[ "$nanocpus" -gt 0 ]]; then pass "Limite CPU configurée ($nanocpus nanocpus)"; else fail_check 'Limite CPU absente'; fi

secret="$(docker exec "$C" python -c 'import os; print(os.path.isfile("/run/secrets/demo_api_key"))')"
if [[ "$secret" == "True" ]]; then pass 'Secret monté via /run/secrets (valeur non affichée)'; else fail_check 'Fichier secret absent'; fi

env="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$C")"
if [[ "$env" != *DEMO_API_KEY* ]]; then pass 'Aucune variable DEMO_API_KEY dans la configuration'; else fail_check 'Secret présent dans les variables d’environnement'; fi

if [[ $fail -ne 0 ]]; then
  echo 'Validation échouée : examiner les contrôles signalés.'
  exit 1
fi

echo 'Validation des principaux paramètres sécurisés réussie.'
