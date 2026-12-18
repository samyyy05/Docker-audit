#!/usr/bin/env bash
set -euo pipefail

echo '===== CONTEXTE DOCKER ====='
docker context show
docker context ls

echo '===== VERSION / SECURITE / AVERTISSEMENTS ====='
docker info --format 'Server={{.ServerVersion}} OperatingSystem={{.OperatingSystem}} OSType={{.OSType}} RootDir={{.DockerRootDir}} SecurityOptions={{json .SecurityOptions}} Warnings={{json .Warnings}}'

echo '===== SOCKET UNIX VISIBLE DEPUIS CET ENVIRONNEMENT ====='
if [[ -S /var/run/docker.sock ]]; then
  stat -c '%A %U:%G %n' /var/run/docker.sock
else
  echo '/var/run/docker.sock non visible ici (peut être normal avec le backend/interop sélectionné).'
fi

echo '===== RAPPEL ====='
echo 'Docker Desktop gère son moteur. Ne pas essayer de le redémarrer avec systemctl depuis Ubuntu/WSL.'
echo 'Ne pas exposer le socket/API Docker sur un port TCP non protégé.'
