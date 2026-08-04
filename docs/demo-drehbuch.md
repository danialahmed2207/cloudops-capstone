# Demo-Drehbuch – Präsentationstag

Ablaufplan für die Live-Demo (Anforderung 4 des Rahmenwerks), abgestimmt auf die
Folien der Präsentation. Max. 10–15 Minuten Gesamtzeit → Demo ca. 4–5 Minuten.

## Vor der Präsentation (15 Min. vorher)

```bash
# 1. Backend starten (Terminal 1)
source ~/.venvs/cloudops-backend/bin/activate
cd backend && uvicorn main:app --port 8000

# 2. Frontend starten (Terminal 2)
cd frontend && npm run dev
```

Checkliste:
- [ ] http://localhost:5173 → App lädt, Tasks sichtbar
- [ ] http://localhost:8000/docs → Swagger lädt
- [ ] Browser-Tabs vorbereitet (App, Swagger, GitHub-Repo, Actions-Seite)
- [ ] Terminal mit großer Schrift (⌘+ mehrmals), dunkles Fenster-Theme
- [ ] Bildschirmschoner/Benachrichtigungen aus (Fokus-Modus an)
- [ ] WLAN prüfen – GitHub-Seiten vorher einmal laden (Cache)
- [ ] Fallback: Screenshots aus docs/screenshots/ geöffnet lassen,
      falls Live-Demo oder WLAN ausfällt

## Demo-Ablauf (nach Folie 3 „Anwendung“ oder am Ende)

**1. App zeigen (1 Min.)** – http://localhost:5173
Aufgabe anlegen („Präsentation halten“), Status durchklicken
(Offen → In Arbeit → Erledigt), Seite neu laden → Daten bleiben (SQLite).

**2. Swagger zeigen (1 Min.)** – http://localhost:8000/docs
„FastAPI generiert diese Doku automatisch aus dem Code.“
GET /api/tasks direkt in Swagger ausführen → dieselben Daten wie in der App.

**3. Tests live laufen lassen (30 Sek.)** – Terminal:
```bash
cd backend && pytest -v
```
10 grüne Tests. Satz dazu: „Genau diese Tests sind das Gate in der Pipeline.“

**4. Test-Gate live beweisen (2 Min., der Höhepunkt)**
Auf einem Wegwerf-Branch einen echten Bug einbauen und zeigen, dass die
Pipeline ihn stoppt – KEINE vorbereitete Attrappe, das passiert wirklich live:

```bash
git checkout -b demo/kaputter-code
# In backend/main.py im health_check "ok" zu "okay" ändern (1 Zeichen!)
pytest          # → test_health schlägt fehl, ROT
```

„Ein einziges falsches Zeichen – und die Tests fangen es ab. Bei einem Push
würde GitHub Actions jetzt den Deploy verweigern (needs: test).“

```bash
git checkout main && git branch -D demo/kaputter-code   # aufräumen
```

**5. GitHub Actions zeigen (1 Min.)** – Actions-Tab im Browser
Echten Lauf öffnen: Test-Job grün ✅, Deploy rot ❌.
„Der Deploy ist rot, weil die AWS-Secrets bewusst noch nicht gesetzt sind –
das Test-Gate davor funktioniert nachweislich. Genau dieser Zustand steht
auch auf meiner Status-Folie.“

## Vorschlag: fehlende Folie „Herausforderungen & Lessons Learned“

Das Rahmenwerk verlangt explizit „Herausforderungen und Lösungen“ (Punkt 6)
und eine „Was lief gut/schlecht“-Folie (Punkt 10). Die Präsentation hat dafür
noch keine eigene Folie. Vorschlag (in Keynote einfügen, z. B. als Folie 9,
im Stil von Folie 8 mit drei Spalten):

**Titel:** 08 · HERAUSFORDERUNGEN — Was schiefging und was ich daraus gelernt habe

| WAS LIEF GUT | WAS WAR SCHWIERIG | WIE GELÖST |
|---|---|---|
| Test-First: 10 API-Tests vor dem ersten Deploy | SQLite wurde nach ~10 s „readonly“ (exFAT-Laufwerk) | Minimal-Reproduktion → NullPool: frische DB-Verbindung pro Request |
| Kleine Docker-Images (Multi-Stage, non-root) | Docker-Build brach ab: macOS-Schattendateien (._*) | dot_clean-Wrapper-Script vor jedem Build |
| Ehrliche Pipeline: Test-Gate nachweisbar aktiv | Container crashte: root-only-Dateirechte von exFAT | COPY --chown im Dockerfile |

**Sprechernotiz:** „Die größte Überraschung war: Alle Tests grün, aber die App
konnte nicht speichern. Der Fehler lag nicht im Code, sondern im Dateisystem
meines externen Laufwerks. Gelernt habe ich daraus zwei Dinge: Erstens, grüne
Tests ersetzen keinen End-to-End-Test gegen das laufende System. Zweitens, wie
man mit einer Minimal-Reproduktion ein mysteriöses Problem systematisch eingrenzt.
Details stehen im Repo unter docs/lessons-learned.md.“

## Wahrscheinliche Prüferfragen (mit Kurzantworten)

- **Warum SQLite und nicht gleich PostgreSQL?** MVP-Prinzip: null Setup, eine
  Datei. Der Wechsel ist über die Umgebungsvariable DATABASE_URL vorbereitet –
  kein Code ändert sich, nur die URL (dank SQLModel/SQLAlchemy).
- **Warum zwei Pipelines?** Staging bei jedem Push auf main = schnelles Feedback.
  Production nur bei Tag v* = bewusste, dokumentierte Releases. Beide teilen
  dasselbe Test-Gate.
- **Was passiert, wenn Tests fehlschlagen?** Der Deploy-Job hat `needs: test` –
  er startet gar nicht erst. (In der Demo live gezeigt.)
- **Wo liegen die Secrets?** Als GitHub-Secrets (AWS-Keys, SSH-Key, Slack-Webhook),
  nie im Code. Im Repo ist nichts Sensibles – es ist öffentlich einsehbar.
- **Warum ist der Deploy-Job rot?** Secrets/Infra bewusst noch offen (Folie 8,
  ehrlicher Status). Das Test-Gate davor arbeitet nachweislich.
- **Warum Multi-Stage-Build?** Build-Werkzeuge (Node, npm) bleiben in Stage 1;
  ausgeliefert wird nur nginx + statische Dateien → kleineres Image, weniger
  Angriffsfläche.
- **Was kostet das auf AWS?** t3.micro im Free Tier; nach Übungen
  `terraform destroy`. Kostenkapitel: docs/architektur.md.
