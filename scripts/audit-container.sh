#!/usr/bin/env bash
set -euo pipefail

C="${1:-audit-demo-insecure}"
docker inspect "$C" >/dev/null

echo "===== AUDIT DU CONTENEUR : $C ====="
printf 'Utilisateur déclaré : '
docker inspect -f '{{json .Config.User}}' "$C"
printf 'UID/GID réels : '
docker exec "$C" python -c 'import os; print(f"uid={os.getuid()} gid={os.getgid()}")'
printf 'Privileged : '
docker inspect -f '{{.HostConfig.Privileged}}' "$C"
printf 'Read-only rootfs : '
docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' "$C"
printf 'CapAdd : '
docker inspect -f '{{json .HostConfig.CapAdd}}' "$C"
printf 'CapDrop : '
docker inspect -f '{{json .HostConfig.CapDrop}}' "$C"
printf 'CapEff du processus PID 1 : '
docker exec "$C" python -c 'print(next((line.strip() for line in open("/proc/1/status") if line.startswith("CapEff:")), "CapEff indisponible"))'
printf 'SecurityOpt : '
docker inspect -f '{{json .HostConfig.SecurityOpt}}' "$C"
printf 'PortBindings : '
docker inspect -f '{{json .HostConfig.PortBindings}}' "$C"
printf 'Mounts :\n'
docker inspect -f '{{range .Mounts}}{{println .Type .Source "->" .Destination "RW=" .RW}}{{end}}' "$C"
printf 'Networks : '
docker inspect -f '{{json .NetworkSettings.Networks}}' "$C"
printf 'Resources : '
docker inspect -f 'Memory={{.HostConfig.Memory}} NanoCpus={{.HostConfig.NanoCpus}} PidsLimit={{.HostConfig.PidsLimit}}' "$C"
printf 'Logging : '
docker inspect -f '{{json .HostConfig.LogConfig}}' "$C"
echo '===== FIN ====='
