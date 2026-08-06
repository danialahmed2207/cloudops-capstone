# Nachweis: Staging-Deployment

Stand: 06.08.2026

## Infrastruktur

Der erste Terraform-Apply erstellte die acht geplanten Staging-Ressourcen:

1. VPC `10.0.0.0/16`
2. öffentliches Subnetz `10.0.1.0/24`
3. Internet Gateway
4. öffentliche Route Table
5. Route-Table-Zuordnung
6. Security Group
7. EC2-Key-Pair
8. EC2-Instanz für Staging

Ergebnis des ausgeführten Plans/Applies:

```text
Apply complete! Resources: 8 added, 0 changed, 0 destroyed.
```

Terraform-Code: [`infra/main.tf`](../../infra/main.tf)

## Live-System

- Temporäre URL: <http://18.185.95.188>
- Healthcheck: <http://18.185.95.188/api/health>
- Antwort bei der Verifikation am 06.08.2026: HTTP 200,
  `{"status":"ok"}`
- Frontend bei der Verifikation am 06.08.2026: HTTP 200

Die öffentliche IPv4 ist ein Betriebswert und kann sich nach Stoppen/Starten
ändern. Sie ist kein Secret.

## GitHub Actions

[Staging-Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044)

| Job | Ergebnis |
|---|---|
| `test` | success |
| `build-frontend` | success |
| `deploy-staging` | success |

Der Deploy-Job hängt mit `needs: [test, build-frontend]` von beiden Quality Gates
ab. Anschließend prüft die Pipeline `/api/health`; ohne erfolgreiche Antwort
wird der Lauf rot.

Workflow:
[`.github/workflows/deploy-staging.yml`](../../.github/workflows/deploy-staging.yml)

## Betriebsprüfung

Folgende Kriterien sind erfüllt:

- Frontend öffentlich erreichbar
- FastAPI-Healthcheck erfolgreich
- CRUD über Frontend/API möglich
- Docker-Compose-Stack mit Restart-Policy
- Deployment reproduzierbar über das zentrale Deploy-Skript

Deploypfad: [`scripts/deploy-server.sh`](../../scripts/deploy-server.sh)

## Grenzen

- nur HTTP, kein TLS
- SSH für GitHub-hosted Runner breit freigegeben
- öffentliche IPv4 nicht dauerhaft reserviert
- Staging verursacht bei laufender EC2/EBS möglicherweise Kosten
