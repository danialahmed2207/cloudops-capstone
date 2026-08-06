# Architektur & Kosten (für die IHK-Präsentation)

## Architektur-Überblick (finaler Stand, 06.08.2026)

```
Entwickler
   │  git push (main)                          git tag v1.x.x
   ▼                                            ▼
GitHub Actions: Tests + Build ─► STAGING      GitHub Actions: Tests + Build ─► PRODUCTION
   │  Deploy per SSH, Healthcheck               │  Deploy-Schleife, Healthcheck pro Server + ALB
   ▼                                            ▼
1× EC2 (t3.micro)                         Application Load Balancer
   │  Docker Compose (nginx + FastAPI)          │  Healthcheck /api/health
   │                                            ▼
   │                                       2× EC2 (t3.micro, 2 AZs)
   │                                            Docker Compose (nginx + FastAPI)
   ▼                                            ▼
Terraform: VPC 10.0.0.0/16 · 2 Subnets (2 AZs) · Security Groups · EC2 · ALB
           S3 Remote State (versioniert/verschlüsselt) · CloudWatch-Alarme · SNS
```

> Umsetzung des Diagramms als Bild: siehe `docs/screenshots/` bzw. Präsentation.
> Betrieb (URLs, Befehle, Cleanup): `docs/betrieb.md`. Echte Ausgaben: `docs/nachweise/`.

## Design-Entscheidungen

- **Test-Gates:** Deploy nur, wenn Backend-Tests **und** Frontend-Build grün sind
  (`needs: [test, build-frontend]`) – in Staging wie Production.
- **Ein Deploy-Pfad:** `scripts/deploy-server.sh` wird von beiden Workflows und
  manuell genutzt (verhindert Abweichungen, s. Lessons Learned Nr. 6).
- **Production abschaltbar:** `enable_prod`-Schalter in `infra/prod.tf`
  (default `false`) – ALB + Prod-Instanzen sind nach dem Nachweis sofort
  wieder abbaubar, Staging bleibt unberührt.
- **Kein AWS-Zugriff aus GitHub Actions:** Deploy komplett per SSH/Docker –
  keine AWS-Credentials als GitHub-Secrets nötig (kein OIDC erforderlich).

## Kosten-Argumentation (Business-Fokus)

- **Free Tier:** EC2 t3.micro (750 Std./Monat), EBS 30 GB, SNS, bis zu
  10 CloudWatch-Alarme und Basis-Metriken sind frei.
- **Einziger echter Kostenpunkt:** der ALB (~0,0225 $/h ≈ 0,54 $/Tag) –
  deshalb steht Production hinter `enable_prod` und wird nur fuer den
  Nachweis hochgefahren. Gesamtkosten Nachweis: **unter 1 €**.
- **Kostenkontrolle:** Production per Apply (default) abbauen, alles per
  `terraform destroy` – dokumentiert in `docs/betrieb.md`.
- **Serverless-Vergleich:** Lambda/Fargate = AWS patcht selbst (weniger
  Betriebsaufwand), EC2 = Shared Responsibility (du patchst mit).
  Trade-off je nach Last.
- **Anbieter-Vergleich:** AWS vs. Hetzner – Datenübertragung ist bei AWS
  ein Kostenpunkt; ehrliche Abwägung zeigt Reife.

## Präsentations-Hook (Demo)

Bug einbauen → Tests schlagen fehl → Deploy wird übersprungen (Slack: Failure).
Bug fixen → Tests grün → Auto-Deploy → Seite live.
Aussage: „So verhindert Automatisierung fehlerhafte Releases in Produktion."
Details und Ablauf: `docs/demo-drehbuch.md`.
