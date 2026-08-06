# Kostenaufschlüsselung – CloudOps Capstone

Stand: 06.08.2026 | AWS-Region: eu-central-1 (Frankfurt) | Account: sandbox-ahmed-danial

---

## 1. Laufende Ressourcen (aktueller Stand)

### EC2-Instanzen

| Name | Typ | AZ | Stundenpreis | Stunden/Monat | Kosten/Monat |
|---|---|---|---|---|---|
| cloudops-capstone-staging | t3.micro | eu-central-1a | $0.0104 | 730h | **$7.59** |
| cloudops-capstone-prod-1 | t3.micro | eu-central-1a | $0.0104 | 730h | **$7.59** |
| cloudops-capstone-prod-2 | t3.micro | eu-central-1b | $0.0104 | 730h | **$7.59** |
| **EC2-Gesamt** | | | | | **$22.77** |

> **Free Tier:** AWS Free Tier deckt 750h t2/t3.micro/Monat für die ersten 12 Monate.
> Wenn dein Account im Free Tier ist: **$0.00** für alle 3 Instanzen zusammen.
> Außerhalb des Free Tier: **$22.77/Monat**.

### Application Load Balancer (ALB)

| Komponente | Preis | Berechnung | Kosten/Monat |
|---|---|---|---|
| ALB-Grundgebühr | $0.0225/h | 730h × $0.0225 | **$16.43** |
| LCU (Load Balancer Capacity Units) | $0.008/LCU | ~0.25 LCU × 730h × $0.008 | **~$1.46** |
| **ALB-Gesamt** | | | **~$17.89** |

> LCU = Verarbeitete Bytes, Neue Verbindungen, Aktive Verbindungen
> Bei niedrigem Traffic (Demo/Präsentation) realistisch: **$16–20/Monat**

### CloudWatch

| Komponente | Preis | Kosten/Monat |
|---|---|---|
| Basis-Monitoring (CPU, Netzwerk, Disk) | inklusive bei EC2 | **$0.00** |
| Alarm: StatusCheckFailed | $0.10/Alarm | **$0.10** |
| Alarm: CPUUtilization (>80%) | $0.10/Alarm | **$0.10** |
| **CloudWatch-Gesamt** | | **~$0.20** |

### SNS (Simple Notification Service)

| Komponente | Preis | Kosten/Monat |
|---|---|---|
| SNS-Topic (cloudops-capstone-alerts) | $0 | **$0.00** |
| E-Mail-Benachrichtigungen | $2.00/100.000 Nachrichten | **~$0.00** |
| **SNS-Gesamt** | | **~$0.00** |

### S3 (Terraform Remote State)

| Komponente | Preis | Berechnung | Kosten/Monat |
|---|---|---|---|
| Speicher (tfstate + history) | $0.023/GB | ~0.05 GB | **~$0.001** |
| PUT/GET-Requests | $0.005/1.000 | minimal | **~$0.00** |
| **S3-Gesamt** | | | **~$0.02** |

### Datenübertragung (AWS → Internet)

| Komponente | Preis | Berechnung | Kosten/Monat |
|---|---|---|---|
| Erste 100 GB/Monat | $0.09/GB | ~5–10 GB (Demo-Traffic) | **~$0.45–0.90** |
| **Datenübertragung-Gesamt** | | | **~$0.50–1.00** |

> Eingehende Daten (git push, docker pull) sind bei AWS kostenlos.

---

## 2. Gesamtkosten pro Monat

| Szenario | EC2 | ALB | CloudWatch | SNS | S3 | Daten | **Gesamt** |
|---|---|---|---|---|---|---|---|
| **Mit Free Tier** (erste 12 Monate) | $0.00 | $17.89 | $0.20 | $0.00 | $0.02 | $0.50 | **~$18.61** |
| **Ohne Free Tier** | $22.77 | $17.89 | $0.20 | $0.00 | $0.02 | $0.50 | **~$41.38** |

### Aufschlüsselung als Kreisdiagramm (ca.)

| Kostenposten | Anteil (ohne Free Tier) |
|---|---|
| EC2 (3× t3.micro) | 55% |
| Application Load Balancer | 43% |
| CloudWatch Alarme | <1% |
| S3 + Datenübertragung | <1% |
| SNS | <1% |

---

## 3. Einmalige Kosten (bereits angefallen)

Diese Kosten sind bereits verbraucht und können nicht zurückgewonnen werden:

| Komponente | Dauer | Einmalkosten |
|---|---|---|
| Terraform `apply` Ausführungen (mehrfach) | ~2–3h Gesamt | ~$0.06 |
| GitHub Actions Runner (GitHub-hosted, Linux) | ~15 Min/Lauf × ~20 Läufe | **$0.00** (in GitHub Free inkl.) |
| Docker-Image-Builds auf EC2 (npm ci + vite build + pip install) | ~5–8 Min/Server × mehrere Deploys | ~$1.50 (bereits in EC2-Stunden enthalten) |

> GitHub Actions: 2.000 Minuten/Monat kostenlos bei Public Repositories.
> Dein Repo ist public → **$0.00** für alle Pipeline-Läufe.

---

## 4. Kostenoptimierungs-Optionen

| Maßnahme | Einsparung/Monat | Nachteil |
|---|---|---|
| **t3.micro → t3.nano** (0.5 vCPU, 0.5 GB) | ~$4.50/Monat | Performance-Engpass bei Build |
| **ALB durch einzelne EC2 ersetzen** (nur Staging) | ~$17.89/Monat | Kein Load Balancing, keine HA |
| **Instanzen stoppen** (nur ALB zahlen) | ~$22.77/Monat | Systeme offline, IPs ändern sich |
| **terraform destroy** (alles löschen) | ~$41/Monat | Infrastruktur muss neu aufgebaut werden |

---

## 5. Empfohlene Vorgehensweise

1. **Bis zur Prüfung (ca. 1–4 Wochen):** Alles laufen lassen
   - Kosten: **$18–41/Monat** (je nach Free-Tier-Status)
   - Vorteil: Live-Demo jederzeit möglich

2. **Nach der Prüfung:**
   - Option A: `terraform destroy` → **$0/Monat**
   - Option B: Nur ALB + Prod löschen, Staging behalten → **~$8/Monat**
   - Option C: Alles stoppen (nicht terminieren) → **~$18/Monat** (nur ALB + EBS)

3. **S3-Bucket nicht vergessen:**
   - `cloudops-capstone-tfstate-danial-2026` verursacht praktisch keine Kosten ($0.02/Monat)
   - Aber: Wenn du `terraform destroy` machst, bleibt der Bucket bestehen (wird nicht gelöscht)
   - Manuell leeren und löschen, wenn du sicher bist, dass du den State nicht mehr brauchst

---

*Hinweis: Alle Preise basieren auf dem AWS-Preisblatt für eu-central-1 (Frankfurt) vom August 2026. Tatsächliche Kosten können je nach Traffic und Nutzungsmustern leicht variieren. Die genauen Kosten siehst du in der AWS Cost Explorer Console unter: https://console.aws.amazon.com/cost-management/home*
