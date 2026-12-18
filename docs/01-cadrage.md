# 01 : Cadrage de l'audit

## Contexte

Projet pédagogique du module Audit de sécurité : identifier les risques liés aux images, privilèges, secrets, volumes, réseaux, démon Docker, journaux et ressources d'une application conteneurisée.

## Objectif général

Évaluer la configuration de sécurité d'une application Docker de démonstration, établir les écarts, les corriger, puis valider les corrections par des contrôles reproductibles.

## Périmètre inclus

- Docker Desktop + moteur Linux via WSL 2 (ou Docker Engine Linux natif) ;
- image Python de l'application de démonstration ;
- conteneur applicatif ;
- Dockerfile et Docker Compose ;
- réseaux et ports du laboratoire ;
- secret fictif de démonstration ;
- montage fictif en lecture seule ;
- journaux et paramètres de ressources ;
- visibilité du démon et du socket depuis l'environnement de travail ;
- dépôt GitHub et pipeline de scans.

## Hors périmètre

- audit du réseau d'une organisation ;
- test d'intrusion sur un système tiers ;
- contournement d'isolation, évasion de conteneur ou exploitation du noyau ;
- utilisation de données réelles ou de credentials réels ;
- certification CIS complète ;
- déploiement cloud/public.

## Environnement cible à renseigner

| Élément | Valeur observée |
|---|---|
| Système hôte | Windows 11 |
| Version Linux | Ubuntu 22.04 |
| Version WSL | 3.1.0.0 |
| Version Docker Desktop/Engine | 4.103.0 |
| Version Compose | v5.8.1 |
| Version Trivy | 0.77.0 |
| Date de l'audit | 12/17/2026 |
| Auditeur | Sami Benyoussef |

## Critères de réussite

- application initiale et sécurisée démarrent ;
- contrôle de chacun des objectifs du sujet ;
- tests 19, 20 et 21 documentés avec preuve ;
- risques priorisés et corrections expliquées ;
- retests effectués ;
- code et documentation publiés sur GitHub sans secret réel.
