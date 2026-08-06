# Demo-Drehbuch für die Abschlusspräsentation

Ziel: In 4 bis 5 Minuten den vollständigen Weg einer Änderung zeigen, ohne im
Präsentationstermin unnötig neue AWS-Ressourcen oder Releases zu erzeugen.

## Vorbereitung (15 Minuten vorher)

- [ ] Fokus-Modus aktivieren und private Benachrichtigungen ausblenden.
- [ ] Browser-Tabs öffnen:
  1. Staging-App
  2. Staging-Healthcheck
  3. GitHub Staging-Run
  4. GitHub Production-Run `v1.0.0`
  5. Repository-Code für Workflow und Terraform
- [ ] Fallback-Screenshots lokal öffnen.
- [ ] Prüfen, ob die temporären Endpunkte noch erreichbar sind.
- [ ] Keine AWS-Credentials, Secrets oder vollständigen Accountdaten zeigen.

## Empfohlener Ablauf

### 1. Anwendung zeigen (45 Sekunden)

Staging öffnen: <http://18.185.95.188>

- Eine Testaufgabe anlegen.
- Status ändern.
- Seite neu laden und Persistenz zeigen.

Kernaussage:

> Die Anwendung ist bewusst klein. Der Schwerpunkt ist der reproduzierbare Weg
> vom Code bis zum laufenden System.

### 2. Healthcheck und API zeigen (30 Sekunden)

<http://18.185.95.188/api/health>

Erwartete Antwort:

```json
{"status":"ok"}
```

Kernaussage:

> Derselbe Endpunkt wird von GitHub Actions und vom Load Balancer verwendet.

### 3. Quality Gates zeigen (60 Sekunden)

[Staging-Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044)

- `test`: erfolgreich
- `build-frontend`: erfolgreich
- `deploy-staging`: startet erst danach und ist erfolgreich

Im Workflow die Zeile `needs: [test, build-frontend]` zeigen:

<https://github.com/danialahmed2207/cloudops-capstone/blob/main/.github/workflows/deploy-staging.yml>

Kernaussage:

> Wenn eines der Gates rot ist, beginnt der Deploy-Job nicht.

### 4. Production-Nachweis zeigen (60 Sekunden)

[Production-Run 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442)

- Auslöser: Tag `v1.0.0`
- beide Quality Gates grün
- Deployment auf zwei EC2-Server
- Healthcheck pro Server
- Abschlussprüfung über den ALB

Production-Healthcheck:

<http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com/api/health>

Kernaussage:

> Production ist ein echter Tag-Deploy mit zwei Zielsystemen und Load Balancer,
> keine Folien-Simulation.

### 5. Terraform und Monitoring (45 Sekunden)

- [`infra/main.tf`](../infra/main.tf): VPC, Netzwerk, Staging
- [`infra/prod.tf`](../infra/prod.tf): zwei EC2, zwei AZs, ALB
- [`infra/monitoring.tf`](../infra/monitoring.tf): CloudWatch und SNS

Kernaussage:

> Anwendung, Infrastruktur, Monitoring und Abbau sind als Code nachvollziehbar.

## Fallback ohne Internet

Wenn Live-System oder WLAN ausfällt:

1. Screenshots aus `docs/screenshots/` zeigen.
2. Erfolgreiche Run-IDs und Commit `0779ea3` nennen.
3. Den Ausfall nicht verstecken: Healthcheck- und Recovery-Konzept erklären.

## Keine riskante Live-Demo

Während der Prüfung nicht ungeplant:

- `terraform apply`, `terraform destroy` oder AWS-Ressourcen starten,
- ein neues Production-Tag pushen,
- Secrets öffnen,
- echte Fehler in `main` einbauen.

Der vorhandene rote Zwischenlauf kann bei Bedarf als Fehlerbeispiel gezeigt
werden. Für den Erfolgsnachweis dienen die grünen Läufe vom 06.08.2026.

## Wahrscheinliche Prüferfragen

**Warum SQLite statt PostgreSQL?**

Für das MVP ist SQLite schnell und wartungsarm. Hinter mehreren Production-
Instanzen ist die lokale Datenbank aber eine klare Grenze; für einen Dauerbetrieb
würde ich RDS/PostgreSQL verwenden.

**Warum zwei Pipelines?**

Staging liefert bei jedem Push schnelles Feedback. Production wird nur durch ein
bewusstes Versions-Tag ausgelöst.

**Was passiert bei fehlgeschlagenen Tests?**

Der Deploy-Job besitzt `needs: [test, build-frontend]` und startet nicht.

**Warum SSH statt AWS OIDC/SSM?**

Im Student-/Sandbox-Kontext war SSH die erlaubte und nachweisbare Lösung. Für ein
gehärtetes Zielsystem wären kurzlebige OIDC-Credentials und SSM vorzuziehen.

**Wie werden Kosten kontrolliert?**

Production hängt am Terraform-Schalter `enable_prod`; nach dem Nachweis wird sie
separat entfernt. Staging wird nach der Präsentation ebenfalls abgebaut.

**Ist das schon echte horizontale Skalierung?**

Die Web-Schicht läuft auf zwei EC2 hinter einem ALB. Der Datenbestand ist wegen
SQLite noch nicht geteilt. Erst RDS/PostgreSQL würde die Architektur vollständig
horizontal skalierbar machen.
