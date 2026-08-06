# CLAUDE.md – Arbeitskontext für CloudOps Capstone

## Projektziel

CloudOps Capstone ist eine kleine Aufgaben- und Ticketverwaltung. Der fachliche
Schwerpunkt liegt auf einer nachvollziehbaren DevOps-Lösung für Portfolio,
Bewerbungen und IHK-Abschlusspräsentation: Tests, Container, Infrastructure as
Code, Staging, Production, Monitoring und kontrollierter Abbau.

## Aktueller verifizierter Stand (06.08.2026)

- Backend: FastAPI/SQLModel/SQLite, 10 Pytest-Tests.
- Frontend: React/Vite, über Nginx mit `/api` verbunden.
- Container: Multi-Stage-Dockerfiles und Compose-Stack.
- Terraform Remote State: S3-Bucket
  `cloudops-capstone-tfstate-danial-2026`, verschlüsselt, versioniert und nicht
  öffentlich.
- Staging: 1 Terraform-EC2, erfolgreicher Actions-Lauf
  `31096259044`, temporäre IP `18.185.95.188`.
- Monitoring: 2 CloudWatch-Alarme, SNS-Topic und E-Mail-Subscription.
- Production: Tag `v1.0.0`, erfolgreicher Actions-Lauf `31103153442`, 2 EC2 in
  2 Availability Zones hinter einem Application Load Balancer.
- Production-ALB:
  `cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com`.

## Nicht mit dem Capstone vermischen

Der manuell erstellte `Danial_server` (`i-0b419ae00b9c874a5`, alte öffentliche
IP `3.70.225.254`, Default-VPC `172.31.0.0/16`) gehört zum separaten alten
`ci-cd-projekt`. Nicht importieren, nicht terminieren und nicht als Capstone-Host
verwenden.

## Arbeitsregeln

1. Vor Änderungen echten Git- und AWS-Zustand prüfen.
2. Keine neuen Projektkopien, ZIPs oder parallelen Präsentationen erzeugen.
3. Sichere Leseprüfungen bündeln; nur vor wichtigen Meilensteinen fragen:
   - Stoppen oder Löschen von AWS-Ressourcen
   - `terraform apply`
   - Production-Deployment/Tag
   - Merge nach `main`
   - `terraform destroy`
4. Terraform lokal immer mit `AWS_PROFILE=cloudops-capstone` ausführen.
5. Keine Secrets, privaten Schlüssel, `.tfstate`-, `.env`-, `.pem`-, `.db`- oder
   Cache-Dateien committen.
6. `infra/bootstrap/terraform.tfstate` weder committen noch unkontrolliert
   löschen.
7. Änderungen auf einem Feature-Branch committen; keine fremden Änderungen
   aufnehmen.

## CI/CD-Konventionen

- Push auf `main` → Backend-Tests + Frontend-Build → Staging-Deploy.
- Tag `v*` → dieselben Gates → Deploy auf beide Production-Server →
  Host- und ALB-Healthchecks.
- Beide Deployments verwenden `scripts/deploy-server.sh` und die Compose-Dateien
  `docker-compose.yml` + `docker-compose.staging.yml`.
- Slack ist optional. Ohne `SLACK_WEBHOOK_URL` werden die Schritte übersprungen.
- GitHub Actions verwendet SSH, weil im Student/Sandbox-Kontext kein dauerhaftes
  IAM-OIDC-Setup vorausgesetzt wird.

## Bekannte Architekturgrenzen

- Nur HTTP; kein TLS/ACM.
- SSH-CIDR derzeit breit für GitHub-hosted Runner.
- Production-EC2 sind zusätzlich direkt über Port 80 erreichbar.
- SQLite ist pro Instanz lokal. Hinter zwei EC2 gibt es deshalb keinen
  gemeinsamen Datenbestand; RDS/PostgreSQL ist der nächste sinnvolle Ausbau.
- Production ist ein zeitlich begrenzter Nachweis und soll nach Screenshots und
  Präsentation wieder entfernt werden.

## Offene Freigabepunkte

- Dokumentation und Präsentation auf Feature-Branch prüfen/mergen.
- Fehlende bereinigte AWS-Konsolenbilder ergänzen.
- Anschließend Production oder gesamte Capstone-Infrastruktur nach
  `docs/cleanup.md` abbauen.
- S3-State-Bucket standardmäßig behalten.

## Dev-Umgebung: bekannte lokale Stolperfallen

- Python-venv bei Bedarf außerhalb eines Pfads mit Doppelpunkt anlegen.
- Die exFAT-/macOS-Sonderfälle sind in `docs/lessons-learned.md` dokumentiert.
- Vor Docker-Builds auf der externen Platte räumt `scripts/docker-up.sh`
  AppleDouble-Dateien auf.
