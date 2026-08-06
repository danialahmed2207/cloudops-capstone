# Nachweis-Index

Alle Angaben beziehen sich auf den tatsächlich ausgeführten Stand vom
06.08.2026. Öffentliche Endpunkte sind temporär und können nach dem Cleanup nicht
mehr erreichbar sein; die GitHub-Actions-Läufe und der getaggte Commit bleiben
als dauerhafter Nachweis erhalten.

| Bereich | Kernergebnis | Dauerhafter Nachweis |
|---|---|---|
| Staging | Tests, Build, SSH-Deploy und Healthcheck erfolgreich | [Run 31096259044](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31096259044) |
| Production | Tag `v1.0.0`, 2 EC2, ALB und alle Healthchecks erfolgreich | [Run 31103153442](https://github.com/danialahmed2207/cloudops-capstone/actions/runs/31103153442) |
| Monitoring | SNS + 2 CloudWatch-Alarme, Recovery-Fall dokumentiert | [`infra/monitoring.tf`](../../infra/monitoring.tf) |
| Release | Production-Code auf Commit `0779ea3` | [Commit 0779ea3](https://github.com/danialahmed2207/cloudops-capstone/commit/0779ea3499e2bb2ed977a27addfb44664cc0621a) |

## Detailnachweise

- [Staging](nachweis-staging.md)
- [Production](nachweis-production.md)
- [Monitoring und Recovery](nachweis-monitoring.md)
- [Screenshot-Checkliste](../screenshots-guide.md)
- [Cleanup und Kostenabbau](../cleanup.md)

## Verifikationsprinzip

Der Projektstatus wird nicht nur aus Quellcode abgeleitet. Verwendet werden vier
Evidenzebenen:

1. Terraform-Code für die beabsichtigte Infrastruktur.
2. GitHub-Actions-Läufe für tatsächlich ausgeführte Tests und Deployments.
3. HTTP-Healthchecks gegen die laufenden Zielsysteme.
4. AWS-Konsolen- beziehungsweise CLI-Nachweise für Ressourcen und Monitoring.

Secrets, private Schlüssel, Session-Credentials und Terraform-State sind nicht
Bestandteil der öffentlichen Nachweise.
