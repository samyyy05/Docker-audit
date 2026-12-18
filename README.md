# Audit de sécurité des conteneurs Docker

> Toutes les valeurs sensibles de ce dépôt sont fictives. N'utilisez pas ce laboratoire pour auditer un système sans autorisation.

## But

Comparer une configuration de conteneur initiale volontairement faible à une configuration durcie, puis vérifier les améliorations par des commandes Docker, des tests réseau et Trivy.

Le laboratoire répond aux objectifs de l'énoncé :

- Provenance, fraîcheur, configuration des images et composants obsolètes ;
- Exécution root, mode privileged, capacités Linux et montages ;
- Ports publiés, réseaux, interfaces d'écoute et communications inter-conteneurs ;
- Secrets placés dans les configurations ou les images ;
- Paramètres du démon, accès au socket Docker, journaux et limites de ressources.

## Prérequis

- Windows 10/11 compatible avec Docker Desktop, ou Linux avec Docker Engine ;
- Docker Desktop avec moteur WSL 2 et intégration Ubuntu si vous êtes sous Windows ;
- Docker Compose v2 (`docker compose`) ;
- Git ;
- Trivy.

## Démarrage rapide (Ubuntu / WSL)

1. Créer les fichiers de configuration locale :

   ```bash
   cp .env.example .env
   ```

   Pour une image figée, remplacer dans `.env` le tag par le digest réellement relevé avec `docker buildx imagetools inspect`.

2. Créer le fichier secret local fictif :

   ```bash
   cp secrets/demo_api_key.txt.example secrets/demo_api_key.txt
   ```

3. Vérifier l'environnement :

   ```bash
   bash scripts/preflight.sh
   ```

4. Lancer la configuration initiale :

   ```bash
   docker compose -p audit-insecure -f compose.insecure.yaml config --quiet
   docker compose -p audit-insecure -f compose.insecure.yaml up --build -d
   curl http://localhost:8081/health
   ```

5. Inspecter :

   ```bash
   bash scripts/audit-container.sh audit-demo-insecure
   docker compose -p audit-insecure -f compose.insecure.yaml run --rm probe-allowed
   docker compose -p audit-insecure -f compose.insecure.yaml run --rm probe-denied
   ```

   Le test `probe-denied` doit échouer : c'est le résultat attendu, car le service n'est pas connecté au réseau non autorisé.

6. Arrêter l'environnement initial et démarrer la configuration sécurisée :

   ```bash
   docker compose -p audit-insecure -f compose.insecure.yaml down
   docker compose -p audit-secure -f compose.secure.yaml config --quiet
   docker compose -p audit-secure -f compose.secure.yaml up --build -d
   curl http://127.0.0.1:8082/health
   bash scripts/validate-secure.sh audit-demo-secure
   ```

7. Exécuter les tests réseau :

   ```bash
   bash scripts/network-tests.sh audit-secure compose.secure.yaml
   ```

8. Scanner l'image et produire le SBOM :

   ```bash
   mkdir -p reports
   trivy image --format json --output reports/image-secure.json docker-audit-demo:secure
   trivy image --format cyclonedx --output reports/sbom-secure.cdx.json docker-audit-demo:secure
   trivy config --format json --output reports/configuration.json .
   trivy fs --scanners secret --format json --output reports/secrets.json .
   ```

## Fichiers principaux

| Fichier | Fonction |
|---|---|
| `app/app.py` | Application HTTP minimale pour le laboratoire |
| `docker/Dockerfile.insecure` | Image initiale à examiner |
| `docker/Dockerfile.secure` | Image durcie |
| `compose.insecure.yaml` | Configuration initiale à auditer |
| `compose.secure.yaml` | Configuration corrigée |
| `scripts/` | Scripts d'inspection, de vérification et de nettoyage |
| `docs/` | Cadrage, méthode, matrice de contrôles et modèle de rapport |
| `.github/workflows/security-audit.yml` | Pipeline GitHub Actions avec Trivy |

## Sécurité du laboratoire

- `compose.insecure.yaml` est volontairement moins sûr, mais reste limité à une application de démonstration et à un dossier local contenant uniquement un fichier marqueur fictif.
- Le port initial `8081` est publié sur toutes les interfaces de l'hôte. Exécutez ce scénario uniquement sur votre propre machine, sur un réseau de confiance, puis arrêtez-le immédiatement après les tests.
- Le laboratoire **n'active pas** `privileged: true`, ne monte jamais `/var/run/docker.sock`, ne monte pas `/` ni un dossier personnel sensible et n'utilise pas le réseau host.
- Le secret du dépôt est un exemple fictif. Le fichier `secrets/demo_api_key.txt` est ignoré par Git.
- Le dossier `reports/` contient des modèles ou des résultats à générer. Ne prétendez pas qu'un scan a réussi avant de l'avoir exécuté.

## Référentiels et documentation

- CIS Docker Benchmark : <https://www.cisecurity.org/benchmark/docker>
- NIST SP 800-190 : <https://csrc.nist.gov/pubs/sp/800/190/final>
- Docker Engine security : <https://docs.docker.com/engine/security/>
- Docker Compose services : <https://docs.docker.com/reference/compose-file/services/>
- Trivy : <https://trivy.dev/docs/latest/>
