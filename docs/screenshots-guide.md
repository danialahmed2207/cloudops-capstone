# Screenshot-Checkliste für Repository und Präsentation

Diese Bilder werden direkt in der AWS-Konsole und in GitHub aufgenommen. Keine
Screenshots nachbauen oder mit Beispieldaten füllen.

## Vor jedem Screenshot

- Browser-Zoom so wählen, dass Name, Status und Region lesbar sind.
- AWS-Region `eu-central-1` sichtbar lassen.
- Account-ID, Benutzer-/Rollenmenüs, E-Mail-Adressen und offene Browser-Tabs
  möglichst ausblenden oder zuschneiden.
- Niemals Access Keys, Session-Tokens, private Schlüssel, GitHub Secrets oder
  Terraform-State zeigen.
- Nur PNG-Dateien in `docs/screenshots/` ablegen.

## Benötigte AWS-Bilder

### 1. EC2-Übersicht

Filter: Tag/Name beginnt mit `cloudops-capstone`.

Sichtbar:

- Staging-Instanz
- beide Production-Instanzen
- Instance State
- Instance Type
- Availability Zone

Nicht mit aufnehmen: den alten separaten `Danial_server`, sofern die Ansicht
dadurch unübersichtlich oder missverständlich wird.

Zieldatei: `docs/screenshots/09-aws-ec2-capstone.png`

### 2. Application Load Balancer

Sichtbar:

- Name `cloudops-capstone-prod-alb`
- Status `Active`
- DNS-Name
- beide Availability Zones

Zieldatei: `docs/screenshots/10-aws-alb.png`

### 3. Target Group

Sichtbar:

- Target Group `cloudops-capstone-prod-tg`
- Healthcheck-Pfad `/api/health`
- beide Targets mit Status `Healthy`

Zieldatei: `docs/screenshots/11-aws-targets-healthy.png`

### 4. CloudWatch-Alarme

Sichtbar:

- `cloudops-capstone-staging-statuscheck`
- `cloudops-capstone-staging-cpu-high`
- aktueller Zustand

Zieldatei: `docs/screenshots/12-cloudwatch-alarme.png`

### 5. SNS

Sichtbar:

- Topic-Name
- Subscription-Status `Confirmed`, falls bestätigt

E-Mail-Adresse zuschneiden oder schwärzen.

Zieldatei: `docs/screenshots/13-sns-confirmed.png`

### 6. S3 Remote State

Sichtbar:

- Bucketname
- Versioning: Enabled
- Block public access: On
- Default encryption: Enabled

Keine Objektinhalte und keine State-Datei öffnen.

Zieldatei: `docs/screenshots/14-s3-remote-state.png`

## Benötigte GitHub-Bilder

### Staging

[Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044)

Sichtbar: `test`, `build-frontend`, `deploy-staging` jeweils grün.

Zieldatei: `docs/screenshots/15-actions-staging-success.png`

### Production

[Run 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442)

Sichtbar: Tag `v1.0.0` und alle drei Jobs grün.

Zieldatei: `docs/screenshots/16-actions-production-success.png`

## Reihenfolge

1. AWS-Screenshots aufnehmen.
2. Kurz prüfen, ob keine sensiblen Daten sichtbar sind.
3. Bilder in `docs/screenshots/` ablegen.
4. Präsentation aktualisieren.
5. Erst danach den Cleanup ausführen.
