#!/usr/bin/env bash
# Einziger offizieller Deploy-Befehl fuer den Staging-Server.
# Wird vom GitHub-Actions-Workflow (deploy-staging.yml) per SSH aufgerufen
# und kann manuell genauso genutzt werden:
#   ssh -i ~/.ssh/cloudops-capstone ubuntu@<STAGING_IP> 'bash ~/cloudops-capstone/scripts/deploy-staging.sh'
#
# Hintergrund: Der Compose-Aufruf braucht IMMER beide Dateien (-f docker-compose.yml
# -f docker-compose.staging.yml). Ohne den Staging-Override bindet das Frontend
# den Dev-Port 8080, den die Security Group nicht freigibt -> App von aussen down.
set -euo pipefail

cd ~/cloudops-capstone

git fetch origin main
git reset --hard origin/main

docker compose -f docker-compose.yml -f docker-compose.staging.yml up -d --build
docker compose -f docker-compose.yml -f docker-compose.staging.yml ps
