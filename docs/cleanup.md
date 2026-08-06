# Cleanup & Kostenabbau – CloudOps Capstone

Stand: 06.08.2026

## Aktuelle Kostenübersicht (geschätzt)

| Ressource | Anzahl | Kosten/Monat (geschätzt) |
|---|---|---|
| EC2 t3.micro (Staging) | 1 | $0* (Free Tier: 750h/Monat) |
| EC2 t3.micro (Prod-1, Prod-2) | 2 | $0* (Free Tier: 750h/Monat) |
| Application Load Balancer | 1 | ~$18–22 |
| CloudWatch Alarme | 2 | ~$0.20 |
| SNS (E-Mail) | 1 Topic | ~$0 |
| S3 (Terraform State) | 1 Bucket | ~$0.02 |
| Datenübertragung | minimal | ~$0–2 |

**Gesamt: ca. $20–25/Monat** — solange die EC2-Instanzen im Free Tier liegen.

> *Hinweis:* Das AWS Free Tier gilt für die ersten 12 Monate ab Account-Erstellung.
> Wenn dein Account älter ist, kostet jede t3.micro ca. **$8.50/Monat** →
> Gesamt dann ca. **$45–50/Monat**.

## Option 1: Vollständiger Abbau (terraform destroy)

**Löscht ALLES** — Staging, Production, Monitoring, ALB. Nicht löschbar: S3-Bucket
(muss manuell entleert und gelöscht werden, weil er Versioning/State enthält).

```bash
cd infra/

# 1. Staging abbauen
terraform destroy -var-file=staging.tfvars

# 2. Production abbauen (wenn separater State)
terraform destroy -var-file=prod.tfvars

# 3. Monitoring abbauen
terraform destroy -target=aws_cloudwatch_metric_alarm.staging_statuscheck \
  -target=aws_cloudwatch_metric_alarm.staging_cpu_high \
  -target=aws_sns_topic.alerts
```

**Wichtig:** Nach `terraform destroy` manuell prüfen:
- EC2 Console → keine Instanzen mehr
- ALB Console → kein Load Balancer mehr
- VPC Console → keine cloudops-capstone-VPC mehr

## Option 2: Nur Production abbauen (Staging behalten für Demo)

Wenn du die Präsentation/Demo noch brauchst, aber Production kosten sparen willst:

```bash
cd infra/
terraform destroy -var='enable_prod=false'
```

Staging bleibt erhalten, ALB + 2 Prod-EC2 werden gelöscht.

## Option 3: Instanzen stoppen (keine Datenverluste, sofort wieder startbar)

Kostenlose Alternative zum Destroy — du behältst die Konfiguration, zahlst aber
nur für den ALB (~$20/Monat):

```bash
# Alle 3 Instanzen stoppen (NICHT terminieren!)
AWS_PROFILE=cloudops-capstone aws ec2 stop-instances \
  --region eu-central-1 \
  --instance-ids i-0f9249d602074de6f i-0aede760fe304cd15 i-07c2cede810b710bb

# Wieder starten (vor der Demo/Prüfung):
AWS_PROFILE=cloudops-capstone aws ec2 start-instances \
  --region eu-central-1 \
  --instance-ids i-0f9249d602074de6f i-0aede760fe304cd15 i-07c2cede810b710bb
```

> **Hinweis:** Nach dem Starten ändern sich ggf. die Public IPs! Die Elastic IPs
> müssten neu zugewiesen werden oder du nutzt die neuen IPs.

## Option 4: GitHub-Repository archivieren

Nach Projektabschluss:
- Repo auf GitHub → Settings → Archive this repository
- Bleibt lesbar, aber nicht mehr beschreibbar

## Meine Empfehlung

1. **Bis zur Prüfung:** Option 3 (Instanzen stoppen) oder alles laufen lassen
   ($20–50/Monat sind für einen Monat vertretbar).
2. **Nach der Prüfung:** Option 1 (vollständiger Abbau via `terraform destroy`).
3. **S3-Bucket nicht vergessen:** Manuell leeren und löschen, um dauerhafte
   Kosten zu vermeiden.

## Schnell-Check: Was läuft gerade?

```bash
# Instanzen prüfen
AWS_PROFILE=cloudops-capstone aws ec2 describe-instances \
  --region eu-central-1 \
  --filters Name=tag:Name,Values='cloudops-capstone-*' \
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`].Value|[0],State:State.Name,Type:InstanceType}'

# ALB prüfen
AWS_PROFILE=cloudops-capstone aws elbv2 describe-load-balancers \
  --region eu-central-1 \
  --names cloudops-capstone-prod-alb \
  --query 'LoadBalancers[].{Name:LoadBalancerName,State:State.Code}'
```
