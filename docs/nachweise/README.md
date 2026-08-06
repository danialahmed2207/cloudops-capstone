# Nachweis-Index – CloudOps Capstone

Stand: 06.08.2026  
Projekt: [danialahmed2207/cloudops-capstone](https://github.com/danialahmed2207/cloudops-capstone)

## Übersicht

Dieser Ordner enthält **drei unabhängige Nachweis-Dokumente** mit echten
Kommando-Ausgaben vom Live-System. Jedes Dokument ist so geschrieben, dass es
auch ohne Zugriff auf die AWS-Console nachvollziehbar ist.

| Dokument | Inhalt |
|---|---|
| [`nachweis-staging.md`](nachweis-staging.md) | Staging-Deployment auf EC2, CRUD-Funktionsnachweise, Reboot-Verhalten, GitHub Actions Läufe |
| [`nachweis-production.md`](nachweis-production.md) | Production-Release (Tag v1.0.0), ALB-Health, Target-Group-Status, bekannte Grenze (SQLite pro Host) |
| [`nachweis-monitoring.md`](nachweis-monitoring.md) | CloudWatch Alarme, SNS-Benachrichtigung, Recovery-Fall (06.08.2026), Container-Logs |

## Live-Systeme

| Umgebung | URL |
|---|---|
| Staging | http://18.185.95.188 |
| Production (ALB) | http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com |

## Wichtige GitHub Actions Läufe

| Lauf | Zweck | Ergebnis |
|---|---|---|
| [Run 31059094472](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31059094472) | Erster echter Staging-Deploy | ✅ test / build-frontend / deploy-staging |
| [Run 31060083845](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31060083845) | Einheitlicher Deploy-Pfad | ✅ alle Jobs grün |
| [Run 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442) | Production-Release v1.0.0 | ✅ test / build-frontend / deploy-prod |

## Zugehörige Dokumente im Repo

- [`../lessons-learned.md`](../lessons-learned.md) — Sechs echte Probleme mit Debugging-Vorgehen
- [`../demo-drehbuch.md`](../demo-drehbuch.md) — Ablaufplan für die Live-Präsentation
- [`../architektur.md`](../architektur.md) — Architektur-Überblick & Kosten-Argumentation
