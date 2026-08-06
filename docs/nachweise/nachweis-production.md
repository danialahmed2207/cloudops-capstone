# Nachweis: Production-Deployment `v1.0.0`

Stand: 06.08.2026

## Release

- Tag: [`v1.0.0`](https://github.com/danialahmed2207/cloudops-capstone/tree/v1.0.0)
- Commit: [`0779ea3`](https://github.com/danialahmed2207/cloudops-capstone/commit/0779ea3499e2bb2ed977a27addfb44664cc0621a)
- Workflow: [`.github/workflows/deploy-prod.yml`](../../.github/workflows/deploy-prod.yml)
- Lauf: [GitHub Actions 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442)

## Infrastruktur

`terraform apply -var="enable_prod=true"` erstellte zehn zusätzliche
Production-Ressourcen:

1. zweites öffentliches Subnetz in `eu-central-1b`
2. zweite Route-Table-Zuordnung
3. zwei EC2-Instanzen
4. ALB-Security-Group
5. Application Load Balancer
6. Target Group
7. zwei Target-Group-Attachments
8. HTTP-Listener

```text
Apply complete! Resources: 10 added, 0 changed, 0 destroyed.
```

Terraform-Code: [`infra/prod.tf`](../../infra/prod.tf)

## Quality Gates und Deployment

| Job | Ergebnis | Dauerhafter Link |
|---|---|---|
| `test` | success | [Job 92621504432](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442/job/92621504432) |
| `build-frontend` | success | [Job 92621504356](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442/job/92621504356) |
| `deploy-prod` | success | [Job 92621583012](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442/job/92621583012) |

Im Deploy-Job waren erfolgreich:

- SSH-Setup
- Deployment auf beide Production-Server
- Healthcheck pro Server
- Healthcheck über den Load Balancer

Die optionalen Slack-Schritte wurden übersprungen, weil kein Webhook-Secret
gesetzt war. Das wird bewusst nicht als versendete Benachrichtigung dargestellt.

## Live-System

- ALB: <http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com>
- Healthcheck: <http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com/api/health>
- Antwort am 06.08.2026: HTTP 200, `{"status":"ok"}`
- Beide EC2-Endpunkte antworteten am 06.08.2026 ebenfalls mit HTTP 200 auf
  `/api/health`.

Beim initialen AWS-CLI-Nachweis wurden beide Targets in der Target Group als
`healthy` gemeldet.

## CRUD-Nachweis und wichtige Erkenntnis

Ein Task wurde per `POST /api/tasks` über den ALB angelegt und anschließend per
`GET /api/tasks` gelesen. Damit war der komplette Pfad ALB → Nginx → FastAPI →
SQLite funktionsfähig.

Der Gegencheck der einzelnen Hosts zeigte jedoch die bewusste MVP-Grenze: Der
Task war nur auf der EC2 sichtbar, die den Schreibrequest verarbeitet hatte.
Jede Instanz besitzt ihr eigenes SQLite-Volume. Für einen gemeinsamen,
horizontal skalierbaren Datenbestand ist RDS/PostgreSQL erforderlich.

## Grenzen

- nur HTTP, kein TLS/ACM
- direkte HTTP-Erreichbarkeit der EC2 zusätzlich zum ALB
- lokale SQLite-Datenbank pro Instanz
- kein Auto Scaling
- Production ist temporär und sollte nach dem Nachweis entfernt werden
