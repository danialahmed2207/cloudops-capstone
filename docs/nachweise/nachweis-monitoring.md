# Nachweis: Monitoring & Betrieb

Stand: 06.08.2026.

## CloudWatch (via Terraform `infra/monitoring.tf`)

```
Apply complete! Resources: 4 added, 0 changed, 0 destroyed.
```

Angelegt: SNS-Topic `cloudops-capstone-alerts`, E-Mail-Subscription,
zwei Alarme auf der Staging-Instanz:

```
+-----------------------------------------+-----------------+---------+
| Name                                    | Metrik          | Status  |
+-----------------------------------------+-----------------+---------+
| cloudops-capstone-staging-statuscheck   | StatusCheckFailed|  OK    |
| cloudops-capstone-staging-cpu-high      | CPUUtilization   |  OK    |
+-----------------------------------------+-----------------+---------+
```

- **StatusCheck-Alarm:** feuert, wenn AWS System- oder Instanz-Checks
  2 Minuten lang fehlschlagen (z. B. Haenger nach Reboot).
- **CPU-Alarm:** feuert bei >80 % CPU ueber 10 Minuten (Hinweis auf
  fehlerhaften Deploy oder Prozessproblem auf t3.micro).
- Benachrichtigung per SNS-E-Mail (Subscription muss einmalig per
  Bestaetigungslink aktiviert werden).

Bewusst **nicht** umgesetzt: CloudWatch Agent (Speicher-/Disk-Metriken) –
haette ein IAM-Instance-Profile gebraucht; die Basis-Metriken von EC2
plus die beiden Alarme decken den Betriebsnachweis ohne zusaetzliche
Rechte und Kosten ab.

## Healthcheck-Endpunkt

`GET /api/health` → `{"status":"ok"}` – derselbe Endpunkt wird von
Pipeline (Staging + Prod), ALB Target Group und manuellen Checks genutzt.

## Container-Logs

`docker compose logs --tail=5 backend` auf dem Server zeigt laufende
Health-Requests, u. a. vom GitHub-Actions-Runner nach jedem Deploy:

```
backend-1  | INFO: 172.18.0.2:56046 - "GET /api/health HTTP/1.1" 200 OK
frontend-1 | 20.115.94.226 - "GET /api/health HTTP/1.1" 200 15 "-" "curl/8.5.0"
```

## Fehler- und Wiederherstellungsfall (echt, 06.08.2026)

1. **Simulierter Ausfall:** `docker compose stop backend` →
   externer Healthcheck `HTTP 000` (Ausfall sofort sichtbar).
2. **Recovery-Versuch** mit `docker compose up -d` **ohne** den
   Staging-Override → Container liefen, App blieb aber unerreichbar.
   Ursache per `docker ps` gefunden: Frontend band den Dev-Port
   `8080:80`, den die Security Group nicht freigibt (nur 80 + 22).
3. **Korrekte Wiederherstellung** mit beiden Compose-Dateien →
   Port `80:80`, Health `{"status":"ok"}`, Frontend HTTP 200.

**Gegenmassnahme:** `scripts/deploy-server.sh` ist jetzt der einzige
Deploy-Pfad (GitHub Actions + manuell) und enthaelt immer beide
`-f`-Dateien. Der Vorfall ist zusätzlich in `docs/lessons-learned.md`
dokumentiert (Nr. 6).

## Reboot-Nachweis

Vollstaendiger Instanz-Neustart: beide Container durch
`restart: unless-stopped` nach ~55 s wieder live, Health OK
(Details: `nachweis-staging.md`).
