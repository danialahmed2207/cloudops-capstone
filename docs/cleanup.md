# Cleanup und Kostenabbau

Stand: 06.08.2026

## Sicherheitsregeln

- Alle Befehle im lokalen Projektordner `infra/` ausführen.
- Immer `AWS_PROFILE=cloudops-capstone` verwenden.
- Vor jedem Apply/Destroy den Plan vollständig prüfen.
- Den alten manuellen `Danial_server` nicht terminieren oder importieren.
- Den Bootstrap-State und den S3-State-Bucket standardmäßig behalten.
- Cleanup erst nach Screenshots, Präsentationsnachweisen und ausdrücklicher
  Freigabe durchführen.

## Empfohlene Reihenfolge

### Option A: Nur Production entfernen

Damit bleiben Staging und Monitoring für die Abschlussdemo verfügbar. Entfernt
werden die beiden Production-EC2, das zweite Subnetz, ALB, Target Group,
Listener und zugehörige Production-Ressourcen.

```bash
cd infra
AWS_PROFILE=cloudops-capstone terraform plan \
  -var="enable_prod=false" \
  -out=prod-off.tfplan
```

Erwartung: ausschließlich die zehn Production-Ressourcen werden zerstört;
Staging, Monitoring, VPC und S3-Backend bleiben bestehen.

Erst nach Prüfung und Freigabe:

```bash
AWS_PROFILE=cloudops-capstone terraform apply prod-off.tfplan
```

### Option B: Gesamte Capstone-Infrastruktur entfernen

Nach der Präsentation werden Staging, Monitoring, Production und das gemeinsam
genutzte Netzwerk entfernt.

Zuerst einen Destroy-Plan erzeugen:

```bash
cd infra
AWS_PROFILE=cloudops-capstone terraform plan \
  -destroy \
  -var="enable_prod=true" \
  -out=destroy-capstone.tfplan
```

Vor der Freigabe prüfen:

- Zielkonto und Region stimmen.
- Der Plan enthält nur Ressourcen mit dem Projektpräfix
  `cloudops-capstone` beziehungsweise dem Capstone-Terraform-State.
- `Danial_server` und Ressourcen der Default-VPC erscheinen nicht.
- Der S3-Bootstrap-Bucket erscheint nicht, da er einen getrennten lokalen State
  besitzt.

Erst nach Prüfung und ausdrücklicher Freigabe:

```bash
AWS_PROFILE=cloudops-capstone terraform apply destroy-capstone.tfplan
```

## Nachkontrolle mit AWS CLI

```bash
AWS_PROFILE=cloudops-capstone aws ec2 describe-instances \
  --region eu-central-1 \
  --filters "Name=tag:Project,Values=cloudops-capstone" \
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`]|[0].Value,ID:InstanceId,State:State.Name}' \
  --output table

AWS_PROFILE=cloudops-capstone aws elbv2 describe-load-balancers \
  --region eu-central-1 \
  --query 'LoadBalancers[?contains(LoadBalancerName, `cloudops-capstone`)].{Name:LoadBalancerName,State:State.Code}' \
  --output table
```

Bei vollständigem Cleanup dürfen keine laufenden Capstone-EC2 und kein
Capstone-ALB mehr erscheinen. Terminierte EC2 können noch eine Zeitlang in der
API sichtbar bleiben; entscheidend ist der Zustand `terminated`.

## Warum „Instanzen nur stoppen“ nicht der beste Endzustand ist

Gestoppte EC2 verursachen keine Compute-Stunden, aber EBS-Volumes bleiben
kostenpflichtig. Ein ALB läuft und kostet weiter, auch wenn seine Ziele gestoppt
sind. Für einen reproduzierbaren Terraform-Nachweis ist der kontrollierte Abbau
deshalb sauberer als manuelles Stoppen.

## State-Bucket behalten

Der Bucket `cloudops-capstone-tfstate-danial-2026` gehört zum getrennten
Bootstrap-State. Er bleibt standardmäßig erhalten, damit Versionen und
Terraform-Historie nachvollziehbar bleiben.

Ein vollständiger Bootstrap-Abbau benötigt eine eigene Freigabe. Bei
Versionierung muss der Bucket vor dem Terraform-Destroy zunächst von allen
Objektversionen und Delete Markers geleert werden. Das ist bewusst nicht Teil
des normalen Capstone-Cleanups.

## Kostenhinweis

Solange drei EC2-Instanzen und der Application Load Balancer laufen, können
stundenbasierte Kosten entstehen. Free-Tier-Leistungen und Credits sind
kontospezifisch. Besonders der ALB sollte nach dem Nachweis nicht unnötig weiter
laufen.

- [AWS Free Tier FAQ](https://aws.amazon.com/free/free-tier-faqs/)
- [EC2 On-Demand Pricing](https://aws.amazon.com/ec2/pricing/on-demand/)
- [Elastic Load Balancing Pricing](https://aws.amazon.com/elasticloadbalancing/pricing/)
- [CloudWatch Pricing](https://aws.amazon.com/cloudwatch/pricing/)
