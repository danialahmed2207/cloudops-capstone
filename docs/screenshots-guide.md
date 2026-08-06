# Screenshot-Guide für Prüfer-Nachweise

Stand: 06.08.2026

## Bereits vorhandene Screenshots (`docs/screenshots/`)

Diese Screenshots wurden im Juli 2026 erstellt und decken die Entwicklungsphase ab:

| Datei | Inhalt | Zeitpunkt |
|---|---|---|
| `01-app-desktop-hell.png` | App UI (Light Mode) | Jul 2026 |
| `01-app-docker-stack.png` | Docker Desktop mit laufenden Containern | Jul 2026 |
| `02-api-swagger.png` | FastAPI Swagger UI | Jul 2026 |
| `02-app-desktop-dunkel.png` | App UI (Dark Mode) | Jul 2026 |
| `03-app-mobil.png` | App auf mobilem Viewport | Jul 2026 |
| `03-github-repo.png` | GitHub Repository Übersicht | Jul 2026 |
| `04-api-swagger-doku.png` | Swagger mit ausgeführter API-Operation | Jul 2026 |
| `04-github-actions.png` | GitHub Actions Übersicht | Jul 2026 |
| `05-github-actions-testjob.png` | Test-Job Detailansicht | Jul 2026 |
| `05-github-repo.png` | GitHub Repo (alternative Ansicht) | Jul 2026 |
| `06-github-actions-tests.png` | Pytest-Ergebnisse in Actions | Jul 2026 |
| `07-pytest-gruen.png` | Lokale pytest-Ausgabe (10 Tests grün) | Jul 2026 |
| `08-git-verlauf.png` | Git-Log / Commit-Historie | Jul 2026 |

## Empfohlene zusätzliche Screenshots (AWS-Console)

Diese Screenshots können **nicht headless erstellt** werden und müssen manuell in der
AWS Management Console aufgenommen werden. Sie erhöhen die Glaubwürdigkeit der
Nachweise bei der Prüfung deutlich.

### Checkliste: Screenshots machen (ca. 10 Minuten)

- [ ] **EC2 Dashboard** — Zeigt `cloudops-capstone-staging` und `cloudops-capstone-prod-1/2`
  - Pfad: EC2 → Instances → Filter: `cloudops-capstone`
  - Erwartet: 3 Instanzen, Status "running", Instance-Type t3.micro

- [ ] **EC2 Security Groups** — Zeigt die korrekten Inbound-Regeln (80, 22)
  - Pfad: EC2 → Security Groups → `cloudops-capstone-sg`
  - Erwartet: Port 80 (0.0.0.0/0), Port 22 (My IP oder 0.0.0.0/0)

- [ ] **ALB Übersicht** — Zeigt den Load Balancer mit DNS-Namen
  - Pfad: EC2 → Load Balancers → `cloudops-capstone-prod-alb`
  - Erwartet: Scheme "internet-facing", DNS-Name `cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com`

- [ ] **Target Group Health** — Zeigt beide Targets als "healthy"
  - Pfad: EC2 → Target Groups → `cloudops-capstone-prod-tg` → Targets
  - Erwartet: 2 Targets, Status "healthy"

- [ ] **CloudWatch Alarms** — Zeigt die beiden Alarme im Status "OK"
  - Pfad: CloudWatch → Alarms → `cloudops-capstone-staging-statuscheck` und `cloudops-capstone-staging-cpu-high`
  - Erwartet: State "OK" (grün)

- [ ] **SNS Topic** — Zeigt das SNS-Topic mit E-Mail-Subscription
  - Pfad: SNS → Topics → `cloudops-capstone-alerts`
  - Erwartet: 1 Subscription, Protocol "email", Status "Confirmed"

- [ ] **Terraform State in S3** — Zeigt den S3-Bucket mit State-Datei
  - Pfad: S3 → `cloudops-capstone-tfstate-danial-2026`
  - Erwartet: Datei `terraform.tfstate` vorhanden

- [ ] **GitHub Actions: Grüner Production-Lauf** — Run 31103153442
  - Pfad: GitHub → Actions → Run 31103153442 (Tag v1.0.0)
  - Erwartet: Alle 3 Jobs grün (test, build-frontend, deploy-prod)

### Benennung neuer Screenshots

Bitte die neuen Screenshots mit Präfix `09-` bis `16-` benennen und in
`docs/screenshots/` speichern:

```
09-aws-ec2-instances.png
10-aws-security-groups.png
11-aws-alb.png
12-aws-target-group-healthy.png
13-aws-cloudwatch-alarms.png
14-aws-sns-topic.png
15-aws-s3-tfstate.png
16-github-actions-prod-green.png
```

> **Hinweis:** Die Screenshots sind *optional* für die Dokumentation, aber *empfohlen*
> für die mündliche Prüfung — sie zeigen visuell, dass die Infrastruktur tatsächlich
> in AWS existiert.
