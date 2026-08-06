# Nachweis: Production-Deployment (Tag v1.0.0)

Stand: 06.08.2026. Production besteht aus **2 EC2-Instanzen hinter einem
Application Load Balancer** und wird nur per Git-Tag `v*` ausgerollt.

## Infrastruktur (Terraform, `enable_prod=true`)

```
Apply complete! Resources: 10 added, 0 changed, 0 destroyed.
```

Erstellt zusätzlich zur Staging-Umgebung: zweites Subnetz `10.0.2.0/24`
(eu-central-1b, ALB-Pflicht), 2× EC2 `cloudops-capstone-prod-1/2` (t3.micro),
ALB-Security-Group, Application Load Balancer, Target Group mit
Healthcheck `/api/health`, Listener :80, 2 Target-Attachments.

- ALB-DNS: `cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com`
- Prod-IPs: `3.79.184.84`, `18.196.167.218`

Staging blieb unverändert (`0 to change`).

## Pipeline-Lauf (GitHub Actions, Production)

Tag `v1.0.0` → Run 31103153442: test ✅ build-frontend ✅ deploy-prod ✅

Link: https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442

Der Deploy-Job rollte nacheinander auf beide Server aus
(`scripts/deploy-server.sh` pro Host), prüfte danach jeden Server einzeln
und abschließend den ALB.

## Nachweis über den Load Balancer

```
curl http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com/api/health
→ {"status":"ok"}

Frontend über ALB → HTTP 200

POST über ALB → {"id":1,"title":"Prod-Nachweis via ALB", ...}
GET  über ALB → [ {…id 1…} ]
```

Target Group (AWS CLI): beide Ziele `healthy`:

```
+------+-----------+-----------------------+
| Port |  Status   |         Ziel          |
+------+-----------+-----------------------+
|  80  |  healthy  |  i-0aede760fe304cd15 |
|  80  |  healthy  |  i-07c2cede810b710bb |
+------+-----------+-----------------------+
```

## Bekannte Grenze (ehrlich dokumentiert)

Jede Prod-Instanz hat ihre eigene SQLite-Datenbank (Docker-Volume).
Ein Task, der über den ALB angelegt wird, liegt nur auf **einem** der
beiden Hosts – nachweisbar per Direktabfrage:

```
Host 3.79.184.84:     []
Host 18.196.167.218:  [ {"id":1,"title":"Prod-Nachweis via ALB", …} ]
```

Für den MVP bewusst akzeptiert; der dokumentierte Ausbau ist
**RDS PostgreSQL** als gemeinsame Datenbank (Variable `DATABASE_URL`
liegt dafür bereits als Umgebungsvariable im Backend-Image vor).
