# Architektur und technische Entscheidungen

Stand: 06.08.2026

## Zielbild

```mermaid
flowchart TD
    DEV[Entwickler] -->|Push main| GH[GitHub Actions]
    DEV -->|Tag v*| GH
    GH --> T[Pytest]
    GH --> B[Frontend-Build]
    T --> G{Quality Gates grün?}
    B --> G
    G -->|main| STG[Staging EC2]
    G -->|Tag| ALB[Application Load Balancer]
    ALB --> P1[Production EC2 - AZ a]
    ALB --> P2[Production EC2 - AZ b]
    STG --> CW[CloudWatch + SNS]
```

Terraform stellt VPC, Subnetze, Internet Gateway, Routing, Security Groups,
EC2, ALB, Target Group, Listener, S3 Remote State sowie Monitoring-Ressourcen
bereit. Docker Compose startet auf allen Servern denselben Anwendungsstack.

## Netzwerk

| Komponente | Konfiguration |
|---|---|
| VPC | `10.0.0.0/16` |
| Öffentliches Subnetz A | `10.0.1.0/24` |
| Öffentliches Subnetz B | `10.0.2.0/24`, nur bei `enable_prod=true` |
| Region | `eu-central-1` |
| Production | 2 EC2 in unterschiedlichen Availability Zones hinter einem ALB |

Die Staging- und Production-Instanzen erhalten öffentliche IPv4-Adressen, weil
GitHub-gehostete Runner sie per SSH erreichen. Das ist für das Lernprojekt
einfach und nachvollziehbar, aber nicht das Zielbild für einen dauerhaften
Produktionsbetrieb.

## Datenfluss und Quality Gates

### Staging

1. Push auf `main`.
2. Backend-Tests und Frontend-Build laufen parallel.
3. `deploy-staging` startet nur mit `needs: [test, build-frontend]`.
4. Deployment per SSH und `scripts/deploy-server.sh`.
5. Der Lauf gilt erst nach erfolgreichem `/api/health` als grün.

### Production

1. Ein Tag wie `v1.0.0` startet den Production-Workflow.
2. Dieselben zwei Quality Gates laufen erneut.
3. Der Deploy-Job aktualisiert beide EC2-Instanzen.
4. Jede Instanz wird einzeln geprüft.
5. Abschließend wird der Healthcheck über den ALB ausgeführt.

Nachweise:

- [Staging-Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044)
- [Production-Run 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442)

## Container-Architektur

- Frontend: Node-Buildstufe, danach nur statische Dateien in `nginx:alpine`.
- Backend: Python-Slim-Image, non-root-User, SQLite in Docker-Volume `/data`.
- Nginx liefert die React-SPA aus und leitet `/api` an den Backend-Service weiter.
- `docker-compose.staging.yml` überschreibt den lokalen Port 8080 mit Port 80 und
  setzt `restart: unless-stopped`.

## Terraform-State

Der Remote State liegt im S3-Bucket
`cloudops-capstone-tfstate-danial-2026` mit:

- aktivierter Versionierung,
- serverseitiger AES256-Verschlüsselung,
- vollständigem Public-Access-Block,
- nativem S3-Locking über `use_lockfile = true`.

Der Bootstrap-Ordner verwendet absichtlich lokalen State, weil der State-Bucket
nicht seinen eigenen Zustand hosten kann.

## Monitoring

`infra/monitoring.tf` erstellt:

- ein SNS-Topic,
- eine E-Mail-Subscription,
- einen Alarm für `StatusCheckFailed`,
- einen Alarm bei durchschnittlich mehr als 80 % CPU über zehn Minuten.

Ergänzend dienen `/api/health`, Docker-Status und Container-Logs als einfache
Betriebschecks. Für dieses kleine Projekt ist das verständlicher und günstiger
als eine zusätzliche Monitoring-Plattform.

## Sicherheitsentscheidungen

| Maßnahme | Umsetzung | Grenze / nächster Schritt |
|---|---|---|
| Secrets | GitHub Secrets, nicht im Repository | regelmäßig rotieren |
| Terraform-State | privater, verschlüsselter S3-Bucket | optional KMS statt AES256 |
| Container | Backend läuft ohne Root | Images zusätzlich scannen |
| Netzwerk | HTTP und SSH getrennte Regeln | HTTPS/ACM ergänzen |
| SSH | für GitHub Runner erreichbar | SSM/OIDC/Self-hosted Runner bevorzugen |
| Production-Traffic | ALB mit Healthcheck | EC2-Port 80 nur für ALB-SG freigeben |

## Bewusste MVP-Grenzen

1. **SQLite pro Instanz:** Hinter dem ALB teilen sich die beiden Server keine
   Datenbank. Ein Schreibvorgang kann deshalb nur auf einem Host sichtbar sein.
   Für echte horizontale Skalierung ist RDS/PostgreSQL erforderlich.
2. **Kein HTTPS:** Die Demo läuft nur über HTTP und ist nicht für sensible Daten
   bestimmt.
3. **Keine Auto-Scaling Group:** Zwei explizite EC2-Instanzen machen den Aufbau
   für die Präsentation sichtbar. Ein Dauerbetrieb sollte Launch Templates und
   Auto Scaling verwenden.
4. **SSH statt OIDC/SSM:** Im Student-/Sandbox-Kontext war die einfache,
   nachweisbare Deployment-Strecke wichtiger als zusätzliche IAM-Komplexität.

## Kostenlogik

Laufende Kosten können insbesondere durch drei EC2-Instanzen, EBS und den ALB
entstehen. CloudWatch-Alarme und SNS sind klein, aber nicht pauschal kostenlos.
Ob Free-Tier-Grenzen oder Credits greifen, hängt vom Konto und dessen
Erstellungsdatum ab.

Der richtige Betriebsweg ist deshalb:

1. Nachweise und Screenshots erstellen.
2. Production separat abbauen.
3. Staging nur bis zur Präsentation behalten.
4. Danach die Capstone-Infrastruktur vollständig entfernen.
5. Den S3-State-Bucket für Reproduzierbarkeit behalten, sofern kein kompletter
   Bootstrap-Abbau beschlossen wurde.

Die konkreten Befehle und Sicherheitsprüfungen stehen in
[`cleanup.md`](cleanup.md).
