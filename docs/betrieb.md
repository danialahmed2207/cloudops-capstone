# Betrieb: Staging, Production, Monitoring, Sicherheit, Kosten, Cleanup

Dieses Dokument beschreibt den produktiven Betrieb des Projekts.
Lokale Entwicklung steht im README, Architektur-Begruendung in
`architektur.md`, echte Ausgaben in `nachweise/`.

## Umgebungen

| Umgebung | Ausloeser | Ziel | URL |
|---|---|---|---|
| Lokal | – | Entwicklung | http://localhost:8080 |
| Staging | Push auf `main` | 1 EC2 (t3.micro) | http://18.185.95.188 |
| Production | Tag `v*` | 2 EC2 hinter ALB | http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com |

Oeffentliche IPs der EC2-Instanzen sind ephemer (aendern sich bei
Stop/Start); fuer Production ist der stabile Einstiegspunkt der ALB-DNS-Name.

## Terraform

- **Remote State:** S3-Bucket `cloudops-capstone-tfstate-danial-2026`
  (eu-central-1), versioniert, AES256-verschluesselt, oeffentlich gesperrt,
  natives S3-Locking (`use_lockfile`). Angelegt einmalig ueber
  `infra/bootstrap/` (bewusst mit lokalem State).
- **Dateien:** `main.tf` (Netzwerk + Staging-EC2), `prod.tf`
  (Production hinter Schalter `enable_prod`, default `false`),
  `monitoring.tf` (SNS + CloudWatch-Alarme), `backend.tf`,
  `variables.tf`, `outputs.tf`.
- **Ausfuehrung lokal:** immer mit `AWS_PROFILE=cloudops-capstone`.

```bash
cd infra
terraform init
terraform plan                            # Staging only (Prod aus)
terraform apply                           # Staging anlegen/aktualisieren
terraform apply -var="enable_prod=true"   # Production zusaetzlich aufbauen
terraform apply                           # Production wieder abbauen (default false)
terraform destroy                         # komplette Infra abbauen (Cleanup)
```

## Deployment

Einziger offizieller Deploy-Pfad auf jedem Server:
`scripts/deploy-server.sh` (git reset auf `origin/main` +
`docker compose -f docker-compose.yml -f docker-compose.staging.yml up -d --build`).

Der Staging-Override mappt Port `80:80` (die Security Group gibt nur
80 + 22 frei) und setzt `restart: unless-stopped`. Lokal gilt weiterhin
Port 8080 (nur `docker-compose.yml`).

## GitHub Actions

- **Staging** (`deploy-staging.yml`): Push auf `main` →
  `test` (pytest) + `build-frontend` (npm build) als Gates →
  `deploy-staging` (`needs: [test, build-frontend]`) per SSH →
  Healthcheck, schlaegt der fehl, gilt der Lauf als failed.
- **Production** (`deploy-prod.yml`): Tag `v*` → gleiche Gates →
  Deploy-Schleife ueber alle Prod-IPs → Healthcheck pro Server →
  Healthcheck ueber den ALB. GitHub Environment `production`.
- **Secrets/Variablen:** `EC2_IP_STAGING`, `EC2_IPS_PROD`,
  `SSH_PRIVATE_KEY` (Secrets), `ALB_DNS_NAME` (Variable),
  `SLACK_WEBHOOK_URL` (optional – Slack-Schritte laufen nur,
  wenn das Secret gesetzt ist).
- **Kein AWS-Zugriff aus Actions noetig:** Das Deployment laeuft
  komplett per SSH/Docker. Deshalb liegen **keine** AWS-Zugangsdaten
  (auch keine ablaufenden SSO-Credentials) als GitHub-Secrets;
  OIDC/IAM war nicht erforderlich.

## Monitoring

- CloudWatch-Alarme (StatusCheck, CPU >80 %) auf der Staging-Instanz,
  Benachrichtigung per SNS-E-Mail (`infra/monitoring.tf`).
- Healthcheck-Endpunkt `/api/health` (Pipeline, ALB, manuell).
- Container-Logs: `docker compose logs backend|frontend` auf dem Server.
- Details und echter Stoerfall: `nachweise/nachweis-monitoring.md`.

## Sicherheit

- SSH nur per Schluessel (`cloudops-capstone-deploy`), kein Passwort-Login.
- Security Group oeffnet nur 80 (HTTP, weltweit) und 22 (SSH, `0.0.0.0/0`).
  Die SSH-Oeffnung ist eine **bewusste Sandbox-Entscheidung**:
  GitHub-Actions-Runner haben wechselnde IPs und der heimische
  Anschluss ist IPv6-zentriert – eine IP-Freigabe waere unzuverlaessig.
  Absicherung erfolgt ueber Schluessel-only-Auth; in einer echten
  Unternehmensumgebung kaemen VPN/Bastion oder OIDC zum Einsatz.
- Backend-Container laeuft als non-root (`appuser`), Frontend liefert
  nur statische Dateien (nginx:alpine).
- Keine Secrets im Git-Verlauf; `.gitignore` deckt State, Keys, DB ab.

## Kosten (Stand Nachweis, eu-central-1)

| Ressource | Kosten |
|---|---|
| EC2 t3.micro (Staging + 2× Prod) | Free Tier (750 Std./Monat, erste 12 Konto-Monate), sonst ~0,0104 $/h je Instanz |
| EBS gp3 (8 GB je Instanz) | Free Tier (30 GB), sonst ~0,10 $/GB/Monat |
| ALB | **~0,0225 $/h (~0,54 $/Tag)** + geringe LCU – kein Free Tier |
| SNS / CloudWatch (Basis-Metriken, ≤10 Alarme) | Free Tier |
| S3 State-Bucket | wenige Cent/Monat |

Der komplette Production-Nachweis (einige Stunden) kostet damit **unter
1 €**. Danach: `terraform apply` (Standard `enable_prod=false`) baut den
ALB und die Prod-Instanzen sofort wieder ab.

## Cleanup

```bash
# Nur Production abbauen:
terraform apply                       # enable_prod default false

# Alles abbauen (nach allen Nachweisen):
terraform destroy

# State-Bucket behalten (Standard); loeschen nur nach ausdruecklicher
# Freigabe ueber infra/bootstrap (Reihenfolge: zuerst destroy, dann Bootstrap).
```

## Bekannte Sandbox-Einschraenkungen (ehrlich)

1. **SQLite pro Instanz:** Prod-Hosts teilen keine Daten
   (Ausbau: RDS PostgreSQL, `DATABASE_URL` ist vorbereitet).
2. **SSH 0.0.0.0/0:** s. Sicherheit oben; dokumentierte Abwaegung statt
   unzuverlaessiger IP-Whitelist.
3. **Kein CloudWatch Agent:** haette IAM-Instance-Profile erfordert;
   Basis-Metriken + Alarme reichen fuer den Betriebsnachweis.
4. **SNS-E-Mail:** Subscription muss einmalig per Bestaetigungslink
   aktiviert werden (steht auf `PendingConfirmation`, bis bestaetigt).
5. **Ephemere IPs:** nach Stop/Start der Instanzen muessen
   `EC2_IP_STAGING`/`EC2_IPS_PROD` aktualisiert werden; der ALB-DNS
   ist stabil.

## Screenshots (manuell nachzutragen)

Fuer das oeffentliche Repo nur bereinigte Ausschnitte (keine Tokens,
Session-Credentials oder persoenliche Daten):

- [ ] EC2-Konsole: 3 Instanzen (Staging + 2× Prod) im Status „running"
- [ ] ALB-Konsole: Target Group mit 2× `healthy`
- [ ] CloudWatch-Konsole: beide Alarme im Status OK
- [ ] GitHub Actions: gruener Production-Lauf (Tag v1.0.0)
- [ ] App UI ueber ALB-URL
- [ ] (bereits vorhanden in `docs/screenshots/`: App, Swagger, Pipeline,
      pytest – Stand lokale Entwicklung)
