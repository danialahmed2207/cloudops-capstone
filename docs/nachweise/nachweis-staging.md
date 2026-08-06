# Nachweis: Staging-Deployment

Stand: 06.08.2026. Alle Angaben sind echte Kommando-Ausgaben vom Staging-System.

## Infrastruktur (Terraform)

`terraform apply` in `infra/` (Backend: S3-Bucket `cloudops-capstone-tfstate-danial-2026`):

```
Apply complete! Resources: 8 added, 0 changed, 0 destroyed.

Outputs:
staging_public_ip = "18.185.95.188"
staging_url       = "http://18.185.95.188"
```

Erstellt: VPC `10.0.0.0/16`, Public Subnet `10.0.1.0/24` (eu-central-1a),
Internet Gateway, Route Table + Association, Security Group (80 + 22),
Key Pair, EC2 `cloudops-capstone-staging` (t3.micro, Ubuntu 24.04).

Instanz: `i-0f9249d602074de6f` · private IP `10.0.1.82` · VPC `vpc-066ca86b3588e1bdd`
(klar getrennt von der Default-VPC `172.31.0.0/16` des Alt-Projekts).

## Deployment (Docker Compose auf EC2)

Befehl (einziger offizieller Pfad, `scripts/deploy-server.sh`):

```bash
docker compose -f docker-compose.yml -f docker-compose.staging.yml up -d --build
```

```
NAME                           STATUS        PORTS
cloudops-capstone-backend-1    Up            8000/tcp
cloudops-capstone-frontend-1   Up            0.0.0.0:80->80/tcp
```

## Funktionsnachweise

Frontend: `curl http://18.185.95.188/` → HTTP 200 (React-App „CloudOps Capstone – Tasks")

Healthcheck: `curl http://18.185.95.188/api/health` → `{"status":"ok"}`
(läuft über den Nginx-Proxy des Frontends ins Backend)

CRUD (alle vier Operationen gegen das Live-System):

```
POST   /api/tasks      → 201, {"id":1,"title":"Staging-Nachweis","status":"open"}
GET    /api/tasks      → [ {…id 1…} ]
PATCH  /api/tasks/1    → {"status":"open" → "done"}
DELETE /api/tasks/1    → 204, Liste danach []
```

## Neustartverhalten

Instanz-Reboot (`sudo reboot`) – Container kommen durch
`restart: unless-stopped` (docker-compose.staging.yml) automatisch zurück:

```
Server wieder da nach ~55s
NAMES                          STATUS          PORTS
cloudops-capstone-frontend-1   Up 23 seconds   0.0.0.0:80->80/tcp
cloudops-capstone-backend-1    Up 23 seconds   8000/tcp
Health nach Reboot: {"status":"ok"}   Frontend: HTTP 200
```

## Pipeline-Nachweis (GitHub Actions, Staging)

Erfolgreiche Läufe (Test-Gates → Deploy → Healthcheck):

- Run 31059094472 (erster echter Deploy): test ✅ build-frontend ✅ deploy-staging ✅
- Run 31060083845 (einheitlicher Deploy-Pfad `scripts/deploy-server.sh`): alle Jobs ✅

Link: https://github.com/danialahmed2207/cloudops-capstone/actions/workflows/deploy-staging.yml
