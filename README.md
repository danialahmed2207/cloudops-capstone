# CloudOps Capstone

Eine kleine Aufgaben- und Ticketverwaltung mit einer vollständigen DevOps-Strecke:
automatisierte Tests, Container-Build, reproduzierbare AWS-Infrastruktur, Staging- und
Production-Deployment sowie Monitoring.

> Modul-4-Abschlussprojekt · Syntax Institut · Danial Ahmed · Stand: 06.08.2026

## Projektstatus

| Bereich | Status | Nachweis |
|---|---|---|
| Backend | 10 Pytest-Tests, CRUD und Healthcheck | [`backend/test_main.py`](backend/test_main.py) |
| Frontend | React/Vite, über Nginx mit der API verbunden | [`frontend/src/App.jsx`](frontend/src/App.jsx) |
| Container | Multi-Stage-Builds und Docker Compose | [`docker-compose.yml`](docker-compose.yml) |
| Staging | 1 Terraform-EC2, Deployment bei Push auf `main` | [erfolgreicher Lauf](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044) |
| Production | 2 EC2 in 2 AZs hinter einem ALB, Release per Tag `v*` | [Release-Lauf `v1.0.0`](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442) |
| Monitoring | 2 CloudWatch-Alarme und SNS-E-Mail-Kanal | [`infra/monitoring.tf`](infra/monitoring.tf) |

Temporäre Demo-Endpunkte:

- Staging: <http://18.185.95.188>
- Production: <http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com>
- Healthcheck: jeweils `/api/health` → `{"status":"ok"}`

Die Endpunkte verwenden bewusst nur HTTP und können nach dem Kostennachweis abgebaut werden.
Sie sind keine dauerhaft betriebene Produktivplattform.

## Was das Projekt zeigt

```mermaid
flowchart LR
    A[Git Push oder Tag] --> B[Backend-Tests]
    A --> C[Frontend-Build]
    B --> D{Beide Gates grün?}
    C --> D
    D -->|Push main| E[Staging: 1 EC2]
    D -->|Tag v*| F[Production: ALB + 2 EC2]
    E --> G[Healthcheck]
    F --> G
```

- **Quality Gates:** Kein Deployment ohne erfolgreiche Backend-Tests und Frontend-Build.
- **Infrastructure as Code:** VPC, Subnetze, Security Groups, EC2, ALB, S3 und Monitoring sind in Terraform beschrieben.
- **Reproduzierbare Auslieferung:** Staging und Production verwenden denselben geprüften Docker-Compose-Deploypfad.
- **Betriebsnachweis:** Healthchecks, CloudWatch-Alarme, Logs und ein dokumentierter Recovery-Fall.
- **Kostenkontrolle:** Production kann separat entfernt werden; der vollständige Aufbau lässt sich mit Terraform abbauen.

## Tech-Stack

| Bereich | Technologie |
|---|---|
| Frontend | React, Vite, Nginx |
| Backend | FastAPI, Python 3.12, SQLModel, SQLite |
| Tests | Pytest, FastAPI TestClient, In-Memory-SQLite |
| Container | Docker, Docker Compose, Multi-Stage-Build |
| Infrastruktur | Terraform, AWS VPC, EC2, S3, ALB, Security Groups |
| CI/CD | GitHub Actions, SSH-Deployment, GitHub Environments |
| Monitoring | CloudWatch, SNS, `/api/health`, Docker-Logs |

## Lokaler Start

### Mit Docker Compose

```bash
docker compose up --build
```

Danach:

- Frontend: <http://localhost:8080>
- API über Nginx: <http://localhost:8080/api/health>
- Backend intern: Service `backend` im Compose-Netz

### Ohne Docker

Backend:

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pytest
uvicorn main:app --reload
```

Frontend in einem zweiten Terminal:

```bash
cd frontend
npm ci
npm run dev
```

## CI/CD

### Staging

- Trigger: Push auf `main`
- Gates: `test` und `build-frontend`
- Deploy: erst nach beiden erfolgreichen Gates per SSH
- Workflow: [`.github/workflows/deploy-staging.yml`](.github/workflows/deploy-staging.yml)
- Erfolgreicher Nachweis: [Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044)

### Production

- Trigger: Git-Tag `v*`
- Gates: `test` und `build-frontend`
- Deploy: Schleife über beide Production-Instanzen
- Abschluss: Healthcheck pro Host und über den Application Load Balancer
- Workflow: [`.github/workflows/deploy-prod.yml`](.github/workflows/deploy-prod.yml)
- Erfolgreicher Nachweis: [Run 31103153442 für `v1.0.0`](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442)

Slack-Benachrichtigungen sind optional vorbereitet. Ohne gesetztes
`SLACK_WEBHOOK_URL`-Secret werden diese Schritte kontrolliert übersprungen; der
Production-Nachweis behauptet deshalb keine versendete Slack-Nachricht.

## Terraform

### 1. Remote State vorbereiten

Der Bootstrap-Ordner wird einmalig mit lokalem State ausgeführt. Er erstellt den
verschlüsselten, versionierten und nicht öffentlichen S3-State-Bucket.

```bash
cd infra/bootstrap
AWS_PROFILE=cloudops-capstone terraform init
AWS_PROFILE=cloudops-capstone terraform plan
AWS_PROFILE=cloudops-capstone terraform apply
```

Der lokale Bootstrap-State wird nicht committet und darf nicht unkontrolliert
gelöscht werden.

### 2. Staging und Monitoring

```bash
cd infra
AWS_PROFILE=cloudops-capstone terraform init
AWS_PROFILE=cloudops-capstone terraform plan
AWS_PROFILE=cloudops-capstone terraform apply
```

### 3. Production nur für den Nachweis

```bash
AWS_PROFILE=cloudops-capstone terraform plan -var="enable_prod=true"
AWS_PROFILE=cloudops-capstone terraform apply -var="enable_prod=true"
```

Der Schalter ist standardmäßig `false`. Ein späterer Plan ohne
`-var="enable_prod=true"` plant deshalb den Abbau der Production-Ressourcen. Vor
jeder Anwendung den Destroy-Anteil des Plans prüfen.

## Sicherheit und bekannte Grenzen

- Keine Tokens, Passwörter, privaten Schlüssel, `.env`-, `.tfstate`- oder Datenbankdateien im Repository.
- Terraform-State liegt verschlüsselt und versioniert im privaten S3-Bucket.
- Das Backend läuft im Container ohne Root-Rechte.
- HTTP-Port 80 ist öffentlich; HTTPS/ACM ist für das zeitlich begrenzte Lernprojekt nicht eingerichtet.
- SSH ist derzeit für GitHub-gehostete Runner über `0.0.0.0/0` möglich. Für einen Dauerbetrieb wären OIDC, SSM oder ein Self-hosted Runner mit enger CIDR die bessere Lösung.
- Production verwendet pro EC2 eine lokale SQLite-Datei. Hinter dem ALB ist das **kein geteilter Datenbestand**. Für echte horizontale Skalierung ist RDS/PostgreSQL der nächste fachlich notwendige Schritt.
- Die Instanzen sind für den Nachweis direkt per HTTP erreichbar. Ein gehärtetes Produktionsdesign würde nur den ALB zur App durchlassen.

## Dokumentation und Nachweise

- [Architektur und Entscheidungen](docs/architektur.md)
- [Nachweis-Index](docs/nachweise/README.md)
- [Staging-Nachweis](docs/nachweise/nachweis-staging.md)
- [Production-Nachweis](docs/nachweise/nachweis-production.md)
- [Monitoring- und Recovery-Nachweis](docs/nachweise/nachweis-monitoring.md)
- [Lessons Learned](docs/lessons-learned.md)
- [Demo-Drehbuch](docs/demo-drehbuch.md)
- [Bearbeitbare Abschlusspräsentation](docs/Praesentation.pptx)
- [Screenshot-Checkliste](docs/screenshots-guide.md)
- [Cleanup und Kostenabbau](docs/cleanup.md)

## Kosten und Cleanup

EC2, EBS und insbesondere der Application Load Balancer können laufende Kosten
erzeugen. Ob Gutschriften oder Free-Tier-Vorteile greifen, hängt vom individuellen
AWS-Konto ab. Seit Juli 2025 gelten für neue AWS-Konten Free-Plan- und
Credit-Regeln; deshalb wird hier kein pauschaler Null-Euro-Betrieb versprochen.

- [AWS Free Tier FAQ](https://aws.amazon.com/free/free-tier-faqs/)
- [Elastic Load Balancing – Preise](https://aws.amazon.com/elasticloadbalancing/pricing/)
- [EC2 On-Demand – Preise](https://aws.amazon.com/ec2/pricing/on-demand/)
- [CloudWatch – Preise](https://aws.amazon.com/cloudwatch/pricing/)

Die sicheren, getrennten Abbauwege stehen in [`docs/cleanup.md`](docs/cleanup.md).
Der alte manuelle Server `Danial_server` des separaten CI/CD-Projekts ist
ausdrücklich **nicht** Teil dieses Terraform-States.

## Projektstruktur

```text
cloudops-capstone/
├── backend/                   # FastAPI, SQLModel, Pytest
├── frontend/                  # React/Vite, Nginx
├── infra/
│   ├── bootstrap/             # S3 Remote State (lokaler Bootstrap-State)
│   ├── main.tf                # VPC, Subnetz, Security Group, Staging-EC2
│   ├── monitoring.tf          # SNS und CloudWatch-Alarme
│   └── prod.tf                # optional: 2 EC2 + ALB
├── .github/workflows/         # Staging- und Production-Pipeline
├── scripts/deploy-server.sh   # gemeinsamer Deploypfad
└── docs/                      # Nachweise, Präsentation und Betrieb
```
