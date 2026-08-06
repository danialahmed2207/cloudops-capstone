# Nachweis: Monitoring und Recovery

Stand: 06.08.2026

## Terraform-Monitoring

Der ausgeführte Monitoring-Apply ergänzte vier Ressourcen:

```text
Apply complete! Resources: 4 added, 0 changed, 0 destroyed.
```

| Ressource | Zweck |
|---|---|
| SNS-Topic | zentraler Alarmkanal |
| E-Mail-Subscription | Benachrichtigung nach Bestätigung |
| `StatusCheckFailed`-Alarm | System- oder Instanzproblem über zwei Minuten |
| CPU-Alarm | Durchschnitt über 80 % für zehn Minuten |

Code: [`infra/monitoring.tf`](../../infra/monitoring.tf)

Die E-Mail-Subscription wird erst nach Bestätigung des AWS-Links aktiv. Der
öffentliche Nachweis enthält weder Empfängeradresse noch Session-Credentials.

## Anwendungs- und Containerchecks

- FastAPI: `GET /api/health` → `{"status":"ok"}`
- Docker: `docker compose ps`
- Backend-Logs: `docker compose logs --tail=100 backend`
- Frontend-Logs: `docker compose logs --tail=100 frontend`

Das zentrale Deploy-Skript zeigt nach jedem Start den Compose-Status. GitHub
Actions wartet anschließend auf den HTTP-Healthcheck.

## Dokumentierter Recovery-Fall

### Fehlerbild

Die Container liefen, aber der externe Healthcheck schlug fehl. Der lokale
Compose-Port 8080 passte nicht zur Security Group und zum erwarteten Server-Port
80.

### Behebung

1. `docker-compose.staging.yml` ersetzt die Port-Liste mit `!override` durch
   `80:80`.
2. `scripts/deploy-server.sh` verwendet immer Basis- und Server-Compose-Datei.
3. Staging und Production rufen dasselbe Skript auf.
4. Der Workflow meldet erst nach einem erfolgreichen Healthcheck Erfolg.

### Ergebnis

Nach dem Neuaufbau antwortete `/api/health` wieder mit HTTP 200. Der Recovery-
Weg ist damit reproduzierbar und nicht nur mündlich beschrieben.

## Warum kein CloudWatch Agent?

Für das kleine MVP reichen EC2-Basismetriken, zwei gezielte Alarme,
Anwendungs-Healthcheck und Docker-Logs. Ein zusätzlicher Agent würde IAM-Rollen,
Konfiguration und laufende Logkosten erhöhen, ohne für die Projektentscheidung
einen gleich großen Mehrwert zu liefern.
