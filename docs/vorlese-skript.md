# Vorlese-Skript – CloudOps Capstone Präsentation

> **Gesamtlänge:** ca. 10–12 Minuten (exkl. Demo)  
> **Zielgruppe:** IHK-Prüfer (Fachinformatiker für Systemintegration)  
> **Tonfall:** Professionell, selbstbewusst, ehrlich bei Herausforderungen

---

## Folie 1: Titelfolie

**Anzeigedauer:** 30 Sekunden

**Sprechertext:**

> „Guten Tag, mein Name ist Danial Ahmed. Heute stelle ich Ihnen mein Abschlussprojekt vor:
> **CloudOps Capstone** — eine komplette CI/CD-Pipeline auf AWS, die eine kleine
> Web-App automatisch testet und ausrollt. Der Fokus liegt nicht auf der App selbst,
> sondern auf der Automatisierung: vom `git push` bis zum Live-Server.
> Das Projekt entstand im Rahmen des Modul-4-Abschlussprojekts am Syntax Institut."

**Key Message:** Projekt vorstellen, Scope setzen (Automatisierung, nicht App-Features).

---

## Folie 2: Die Idee

**Anzeigedauer:** 45 Sekunden

**Sprechertext:**

> „Die App selbst ist bewusst einfach gehalten: eine Aufgaben- und Ticket-Verwaltung
> mit React-Oberfläche und FastAPI-Backend. Der eigentliche Fokus liegt auf drei
> Automatisierungs-Ebenen: Erstens, jeder Code-Push wird automatisch getestet.
> Zweitens, bei Erfolg wird automatisch gebaut und ausgerollt. Und drittens:
> die gesamte Infrastruktur ist als Code hinterlegt — mit Terraform.
> Genau diese Automatisierung ist der Alltag im Cloud- und DevOps-Beruf."

**Key Message:** App = MVP, Fokus = DevOps-Praktiken. Nicht komplexe Software, sondern solide Infrastruktur.

---

## Folie 3: So fließt der Code zum Server

**Anzeigedauer:** 1 Minute

**Sprechertext:**

> „So sieht der Weg des Codes aus, Schritt für Schritt. Ich pushe eine Änderung
> auf den `main`-Branch. Sofort startet GitHub Actions, führt zehn pytest-Tests aus.
> Nur wenn alle Tests grün sind — das ist das sogenannte **Test-Gate** — werden
> die Docker-Images gebaut. Erst dann wird die Staging-Umgebung auf AWS aktualisiert.
> Für ein Produktions-Release setze ich einfach ein Versions-Tag wie `v1.0.0` —
> das löst die Production-Pipeline aus. Und über jeden Lauf informiert mich Slack:
> Start, Erfolg oder Fehler."

**Key Message:** Klare Pipeline-Stufen, Test-Gate als zentrales Sicherheitsmerkmal.

---

## Folie 4: Der Tech-Stack

**Anzeigedauer:** 45 Sekunden

**Sprechertext:**

> „Der Tech-Stack ist bewusst pragmatisch gewählt. Frontend mit React und Vite
> für eine schnelle, moderne Oberfläche. Backend mit FastAPI und Python — SQLite
> für den MVP, der Wechsel zu PostgreSQL ist über eine Umgebungsvariable vorbereitet.
> Die Containerisierung erfolgt mit Docker Multi-Stage: Im ersten Schritt baut Node
> die React-App, im zweiten Schritt liefert nur Nginx die statischen Dateien aus —
> kein Node, kein Quellcode im finalen Image. Die Infrastruktur wird komplett mit
> Terraform verwaltet, und die CI/CD-Pipeline läuft über GitHub Actions."

**Key Message:** Moderner, aber pragmatischer Stack. Docker Multi-Stage = Sicherheit + Performance.

---

## Folie 5: Qualität zuerst – das Test-Gate

**Anzeigedauer:** 1 Minute

**Sprechertext:**

> „Das Herzstück der Pipeline ist das Test-Gate. Zehn automatisierte Tests decken
> alle vier CRUD-Operationen ab: anlegen, lesen, ändern, löschen. Plus Fehlerfälle:
> fehlender Titel, ungültiger Status, unbekannte ID. Ein Testlauf dauert nur
> zwölf Sekunden — lokal und in der Pipeline identisch. Der entscheidende Punkt:
> Der Deploy-Job hat `needs: test`. Das bedeutet: **Ohne grüne Tests startet
> kein Deployment.** Kaputter Code erreicht den Server nie. Das werde ich Ihnen
> in der Demo auch live zeigen."

**Key Message:** Test-Gate = zentrales Sicherheitsmerkmal. Nicht nur Test-Coverage, sondern Pipeline-Integration.

---

## Folie 6: Docker – klein, sauber, überall gleich

**Anzeigedauer:** 45 Sekunden

**Sprechertext:**

> „Die Container-Strategie basiert auf zwei Prinzipien: klein und sicher.
> Das Frontend-Image ist ein Multi-Stage-Build: Stage 1 kompiliert mit Node,
> Stage 2 liefert nur Nginx plus die fertigen Dateien — unter 30 MB.
> Das Backend läuft als non-root-User, SQLite-Datenbank in einem persistenten
> Docker-Volume. Ein einziger Befehl startet den kompletten Stack lokal:
> `docker compose up`. Und weil die Container auf dem Server exakt die gleichen
> sind wie lokal, eliminiert das das klassische ‚Bei mir läuft es'-Problem."

**Key Message:** Docker = identische Umgebung überall. Multi-Stage = kleine Images, weniger Angriffsfläche.

---

## Folie 7: Infrastruktur als Code (Terraform)

**Anzeigedauer:** 1 Minute

**Sprechertext:**

> „Die gesamte AWS-Infrastruktur liegt als Code in Terraform vor: VPC mit eigenem
> privaten Netzwerk, öffentliches Subnetz, Internet-Gateway, Security Groups
> — alles reproduzierbar. Die EC2-Instanzen sind t3.micro, also im AWS Free Tier.
> Besonders wichtig: Der Terraform-Remote-State liegt in S3. Das bedeutet,
> mein Laptop und die Pipeline sehen immer denselben aktuellen Stand —
> keine Konflikte. Und wenn das Projekt nicht mehr gebraucht wird:
> `terraform destroy` baut die gesamte Infrastruktur in unter fünf Minuten
> vollständig ab. Das ist Kostenkontrolle par excellence."

**Key Message:** IaC = Reproduzierbarkeit + Kostenkontrolle. Remote State = Teamfähigkeit.

---

## Folie 8: Ehrliche Hürden – und was ich gelernt habe

**Anzeigedauer:** 1 Minute 30 Sekunden

**Sprechertext:**

> „Ich möchte nicht nur die Erfolge zeigen, sondern auch ehrlich über die Hürden
> sprechen — denn genau das zeigt das tatsächliche Verständnis für das System.
> Die größte Überraschung: Alle Tests waren grün, aber die App konnte nicht
> speichern. Der Fehler? Lang offene Datei-Handles auf meinem exFAT-Laufwerk
> wurden nach etwa zehn Sekunden ungültig. Die Diagnose war ein Minimal-Test:
> `sleep(10)` → INSERT → Fehler. Lösung: `NullPool` — frische Datenbankverbindung
> pro Request. Ein weiteres Problem: Der Doppelpunkt im Laufwerkspfad
> ‚Speicher: Macbook' brach venv, npm und Vite, weil `:` unter Unix das
> PATH-Trennzeichen ist. Lösung: venv außerhalb des Projekts, Vite direkt über
> Node aufrufen. Gelernt habe ich: **Grüne Tests ersetzen keinen End-to-End-Test
> gegen das laufende System. Und: Erst reproduzieren, dann fixen.**"

**Key Message:** Ehrlich über Probleme sprechen zeigt Kompetenz. Systematisches Debuggen > raten.

---

## Folie 9: Wo das Projekt heute steht

**Anzeigedauer:** 1 Minute

**Sprechertext:**

> „Stand heute, 6. August 2026, ist das Projekt vollständig umgesetzt.
> Das Backend läuft mit zehn grünen Tests, das React-Frontend ist live angebunden,
> Docker-Stack und GitHub-Pipeline funktionieren. Staging ist live auf der EC2-Instanz
> mit der IP 18.185.95.188. Production besteht aus zwei EC2-Instanzen hinter einem
> Application Load Balancer, erreichbar unter der DNS-Adresse, die Sie hier sehen.
> Beide Targets melden sich als healthy, der Healthcheck-Endpunkt liefert
> `{"status":"ok"}` und CRUD-Operationen über den Load Balancer wurden erfolgreich
> getestet. Das Monitoring läuft über CloudWatch mit SNS-E-Mail-Alerts.
> Alles ist öffentlich nachvollziehbar auf GitHub."

**Key Message:** Projekt ist COMPLETE. Live-URLs nennen = Vertrauen schaffen.

---

## Folie 10: Vielen Dank!

**Anzeigedauer:** 15 Sekunden

**Sprechertext:**

> „Vielen Dank für Ihre Aufmerksamkeit. Ich habe noch einige Minuten für Fragen
> — und ich zeige Ihnen gerne die Pipeline live, von einem Bug-Push bis zum
> erfolgreichen Deploy."

**Key Message:** Offen für Fragen, Live-Demo anbieten.

---

## Demo-Ablauf (nach der Präsentation, ca. 4–5 Minuten)

> **Falls die Prüfer eine Live-Demo wünschen:**

1. **App zeigen (1 Min.):** http://18.185.95.188 — Aufgabe anlegen, Status durchklicken
2. **Healthcheck (30 Sek.):** `curl http://18.185.95.188/api/health`
3. **ALB-Test (30 Sek.):** `curl http://cloudops-capstone-prod-alb-983129731.eu-central-1.elb.amazonaws.com/api/health`
4. **GitHub Actions zeigen (1 Min.):** Run 31103153442 öffnen — alle Jobs grün
5. **Terraform State (1 Min.):** `terraform show` — alle Ressourcen auflisten

---

## Wahrscheinliche Prüferfragen (mit Kurzantworten)

| Frage | Kurzantwort |
|---|---|
| **Warum SQLite und nicht gleich PostgreSQL?** | MVP-Prinzip: null Setup, eine Datei. Wechsel über `DATABASE_URL` vorbereitet — kein Code ändert sich. |
| **Was passiert bei einem Server-Ausfall?** | ALB erkennt unhealthy Target, leitet Traffic auf den zweiten Server. CloudWatch-Alarm feuert per E-Mail. |
| **Warum zwei Pipelines?** | Staging bei jedem Push = schnelles Feedback. Production nur bei Tag = bewusste, dokumentierte Releases. |
| **Wo liegen die Secrets?** | GitHub Secrets (AWS-Keys, SSH-Key, Slack-Webhook). Nie im Code — das Repo ist öffentlich. |
| **Was kostet das?** | Mit Free Tier: ~$18/Monat (nur ALB). Ohne Free Tier: ~$41/Monat. Abbau via `terraform destroy` in 5 Min. |
| **Wie skaliert das?** | Horizontale Skalung: Neue EC2-Instanz ins Target Group hinzufügen. Oder Umstieg auf ECS/EKS mit Auto-Scaling. |
| **Was ist der Unterschied zu Lambda?** | EC2 = Shared Responsibility (ich patche). Lambda = AWS patched. Trade-off: Kontrolle vs. weniger Ops-Aufwand. |

---

*Skript erstellt am 06.08.2026. Alle Live-URLs und IP-Adressen entsprechen dem aktuellen Systemstand.*
