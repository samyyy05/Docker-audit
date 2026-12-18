# 02 : Méthodologie d'audit

## Références

- CIS Docker Benchmark — utiliser la version réellement consultée pendant l'audit, noter son numéro dans le rapport.
- NIST SP 800-190 — Application Container Security Guide.
- Documentation officielle Docker Engine Security et Docker Compose.
- Documentation Trivy pour l'analyse des images, configurations, secrets et SBOM.

## Cycle d'audit

1. **Cadrer** : définir les machines, les ressources, les exclusions et les autorisations.
2. **Inventorier** : recenser moteur, images, tags, digests, conteneurs, réseaux, ports, volumes et outils.
3. **Tester** : exécuter les contrôles techniques associés au périmètre.
4. **Collecter** : enregistrer commande, date, résultat et preuve.
5. **Évaluer** : décrire scénario de risque, impact et vraisemblance.
6. **Recommander** : proposer une mesure technique proportionnée.
7. **Corriger** : appliquer la configuration sécurisée.
8. **Retester** : répéter le contrôle et confirmer son état.
9. **Rapporter** : synthétiser les écarts, résiduels et limites.

## Gravité

La gravité est évaluée qualitativement selon l'exposition, l'impact, les privilèges et la facilité d'exploitation. Pour une CVE, relever le CVSS fourni par la source et la version du score. Ne pas attribuer un CVSS à une mauvaise configuration sans base appropriée.

| Niveau | Interprétation indicative |
|---|---|
| Critique | Compromission majeure plausible ou contrôle extrêmement dangereux exposé |
| Élevé | Impact important sur l'hôte, les données ou la disponibilité |
| Moyen | Exposition ou affaiblissement significatif nécessitant correction planifiée |
| Faible | Impact limité ou mesure de défense en profondeur |
| Information | Observation utile sans vulnérabilité démontrée |

## Règles de preuve

Chaque preuve doit inclure : identifiant du contrôle, date, commande/outils, sortie non altérée, interprétation et résultat. Masquer toute donnée privée. Les scans sont horodatés car les bases CVE changent.

## Limites

Le laboratoire est une démonstration ciblée et ne représente pas un contrôle exhaustif CIS. Docker Desktop et Docker Engine Linux natif n'exposent pas les mêmes éléments de gestion du démon. Une absence de résultat Trivy ne constitue pas une garantie absolue d'absence de vulnérabilité.
