# 🏝️ Roblox-Tycoon – Projektplan

> **Status:** Nur Planung. Noch kein Code, noch kein Studio-Place.
> **Thema:** Schwebende Insel-Fabrik ✅ · **Arbeitstitel:** *Sky Island Factory* (Name noch offen)

---

## 1. Pitch

Jeder Spieler bekommt eine eigene **schwebende Insel**. Darauf baut er Schritt für Schritt
eine Fabrik: **Erzeuger** spucken Rohstoffe aus, **Förderbänder** bringen sie zu
**Veredlern**, die den Wert erhöhen, und am Ende landet das Geld in der **Kasse**.
Mit dem Geld kauft man die nächsten Teile, bis die Insel voll ist. Dann folgt der
**Rebirth**: alles zurücksetzen und mit einem dauerhaften Multiplikator neu starten.

Dazu kommen **Überraschungen und Geheimnisse**: goldene Drops, Sternschnuppen-Regen und
versteckte Easter Eggs, die man in einem Sammelbuch abhakt.

**Zielgruppe:** Gelegenheitsspieler, auch Mobile. Kurze Sessions (10–20 min) sollen sich lohnen,
lange Sessions sollen sich nach echtem Fortschritt anfühlen.

## 2. Core Loop

```
 Erzeuger ──► Förderband ──► Veredler (×Wert) ──► Kasse
     ▲                                             │
     │                          Spieler läuft drüber, Geld aufs Konto
     │                                             ▼
     └──────────── neue Teile kaufen ◄──────────  Cash
                         │
              Insel voll? ──► Rebirth (Reset + dauerhafter Multiplikator)
```

Die Kasse sammelt Geld, bis der Spieler sie leert. So bleibt er in Bewegung und
kommt regelmäßig an den nächsten Kauf-Buttons vorbei.

## 3. Umfang

### MVP (erste spielbare Version)
- Inseln automatisch zuweisen (6 Spieler pro Server) und beim Verlassen freigeben
- Kauf-Pads in fester Reihenfolge, jedes schaltet das nächste frei
- 3 Erzeuger-Stufen, Förderband, 2 Veredler, Kasse
- ~30 kaufbare Teile (Erzeuger, Upgrades, Wände/Deko als Füller)
- Cash-Anzeige (HUD) und `leaderstats`
- **Basis-Juice** (siehe 5.1): Zähler rollt hoch, Teile ploppen beim Kauf rein
- **Speicherung**: Geld und gekaufte Teile bleiben erhalten

### Version 1.1
- Rebirth mit Multiplikator
- Überraschungen: goldene Drops, Sternschnuppen-Regen, Himmelskisten (siehe 5.3)
- Offline-Einnahmen und tägliche Belohnung (siehe 5.4)
- Globales Leaderboard (OrderedDataStore)
- Tutorial-Pfeil zum nächsten günstigsten Pad

### Version 1.2
- Sammelbuch „Entdeckungen“ mit Easter Eggs und Badges (siehe 6)
- Inseln besuchen und liken, Freundes-Bonus (siehe 5.5)
- Saison-Events nach Datum (Schnee im Dezember, Kürbisse an Halloween)

### Später (Ideen-Pool, nicht festgelegt)
- Gamepässe (z. B. 2× Cash, Auto-Kasse) und Developer Products, nur nach den Regeln aus Abschnitt 7
- Kleine Quests
- Helfer-NPCs oder Pets mit Boni
- Zweite Insel-Zone / Biome

## 4. Ökonomie & Progression (Startwerte, werden gebalanced)

| Größe | Formel / Wert | Kommentar |
| --- | --- | --- |
| Preis eines Teils | `Basis × 1,15^Index` | exponentiell, klassische Tycoon-Kurve |
| Einkommen/s | `Σ(Erzeuger-Wert) × Veredler-Mult × Rebirth-Mult × Event-Mult` | wird **nur auf dem Server** berechnet |
| Kauf-Takt | am Anfang alle 20–40 s, später alle 2–3 min | wichtigster Wert für das Spielgefühl, siehe 5.2 |
| Rebirth-Kosten | `1 000 000 × 2^Rebirths` | |
| Rebirth-Multiplikator | `1 + 0,5 × Rebirths` | |
| Ziel: Insel voll | ~45–60 min beim ersten Durchlauf | danach jeder Durchlauf schneller |

Alle Zahlen stehen später zentral in `shared/Config/`, damit Balancing nur eine Stelle betrifft.

## 5. 🎉 Glücksgefühle: der Dopamin-Loop

Glücksgefühle im Spiel kommen aus vier Quellen:

1. **Sofortiges, sattes Feedback:** jede Aktion fühlt sich gut an.
2. **Immer ein Ziel in Reichweite:** der nächste Schritt ist sichtbar und fast geschafft.
3. **Überraschungen:** Belohnungen, die man nicht vorhersehen kann.
4. **Entdecken und Zeigen:** Geheimnisse finden und den Fortschritt anderen zeigen.

Diese Quellen laufen auf vier Zeitebenen gleichzeitig:

| Ebene | Zeitraum | Was passiert | Abschnitt |
| --- | --- | --- | --- |
| Juice | Sekunden | Münzen fliegen, Sounds, Teile ploppen rein | 5.1 |
| Nächstes Ziel | Minuten | Fortschrittsbalken, leuchtendes Pad, Insel wächst | 5.2 |
| Überraschung | Session | goldene Drops, Sternschnuppen, Himmelskisten | 5.3 |
| Wiederkommen | Tage | Offline-Einnahmen, Tagesbelohnung, Sammelbuch, Freunde | 5.4–6 |

### 5.1 Juice: jede Aktion fühlt sich gut an
- **Kassieren:** Der Cash-Zähler rollt hoch statt zu springen. Münzen fliegen von der Kasse ins
  HUD, und der Ton wird höher, je größer der Betrag ist.
- **Kaufen:** Das Teil wächst mit Squash & Stretch aus dem Boden, dazu ein kleiner
  Konfetti-Burst. Direkt danach leuchtet das nächste Pad auf.
- **„Kann ich mir leisten!“:** Sobald ein Pad bezahlbar ist, glitzert es und spielt ein kurzes
  „Ding“. Das ist einer der stärksten Momente im Tycoon.
- **Neue Größenordnung:** Beim ersten Mal über 1K, 1M und 1B gibt es einen kurzen Flash,
  einen eigenen Sound und ein Abzeichen im HUD.
- **Vibration** auf Handy und Controller bei großen Momenten (HapticService).

### 5.2 Immer ein Ziel in Reichweite
- Ein **Fortschrittsbalken zum nächsten Teil** im HUD („noch 230 $“).
- Der **Kauf-Takt** ist am Anfang schnell (alle 20–40 s), damit man sofort im Flow ist, und wird
  langsam länger. Die Kurve steht in `Config/Economy`.
- Der **Insel-Fortschritt** wird in % angezeigt. Bei **25 / 50 / 75 / 100 %** verändert sich die
  Insel sichtbar: Bäume wachsen, ein Wasserfall erscheint, dann ein Leuchtturm, zum Schluss ein
  Regenbogen.
- Der **Rebirth-Balken** füllt sich sichtbar und macht Lust auf den Neustart.

### 5.3 Überraschungen (kostenlos, vom Server ausgewürfelt)

| Ereignis | Chance / Takt | Belohnung |
| --- | --- | --- |
| Goldener Drop | 1 von 150 Drops | ×10 Wert, Glitzer, eigener Sound |
| Regenbogen-Drop | 1 von 5 000 Drops | ×100 Wert und Ansage an den ganzen Server |
| Sternschnuppen-Regen | alle ~15 min, für alle Spieler | Sterne einsammeln, dann 60 s doppeltes Einkommen |
| Himmelskiste | ~alle 8 min, landet auf einer zufälligen Insel | Cash-Bonus oder ein Deko-Teil |
| Glückskauf | 1 von 20 Käufen | „Glück gehabt! 50 % zurück“ |

Der Server würfelt **alles** aus und schickt dem Client nur, welchen Effekt er zeigen soll.
Die Chancen stehen offen in der Config.

### 5.4 Willkommen zurück
- **Offline-Einnahmen:** Beim Join steht da „Deine Fabrik hat 12.4K verdient, während du weg
  warst“. Gedeckelt auf max. 2 h und 50 % der normalen Rate.
- **Tägliche Belohnung** als 7-Tage-Kalender. Ein verpasster Tag setzt **nicht** zurück, man macht
  einfach beim nächsten Tag weiter.

### 5.5 Gemeinsam spielen
- **Inseln besuchen und liken.** Die Insel mit den meisten Likes im Server trägt eine Krone.
- **Freundes-Bonus:** +10 % Einkommen pro Freund im Server, maximal +30 %.
- **Server-Ansagen** bei Regenbogen-Drops, Rebirths und gefundenen Geheimnissen.

## 6. 🥚 Easter Eggs & Geheimnisse

Kern ist das **Sammelbuch „Entdeckungen“** mit leeren **???-Feldern**. Leere Felder machen
neugierig. Jedes gefundene Geheimnis gibt ein **Roblox-Badge**, das für immer im Profil bleibt und
das man Freunden zeigen kann. Ein paar Felder haben einen kleinen Hinweistext, die anderen nicht.

| # | Geheimnis | Wie findet man es? | Belohnung |
| --- | --- | --- | --- |
| 1 | **Die Wolken-Ente** | Eine Gummiente treibt auf einer Wolke unter der Map. Anklicken → „Quak!“ | Badge |
| 2 | **Die verlorene Insel** | Unter den Wolken, nur über einen unsichtbaren Sprungpfad erreichbar | Badge + Deko „Mini-Insel“ |
| 3 | **NICHT DRÜCKEN** | Ein roter Knopf mit Warnschild. Drücken → 10 s Disco auf der Insel. Nach 100× drücken… | Badge |
| 4 | **Geisterstunde** | Um Mitternacht (Ortszeit des Spielers) leuchten die Förderbänder neon und ein Geister-Drop erscheint | Badge |
| 5 | **Das Statuen-Rätsel** | 4 Statuen am Spawn in der richtigen Reihenfolge berühren, der Hinweis steht versteckt auf einem Schild | Geheimtür + Badge |
| 6 | **Der geduldige Vogel** | 3 min still stehen → ein Vogel landet auf deinem Kopf | Badge |
| 7 | **Der Entwickler** | Irgendwo sitzt eine Entwickler-Figur mit wechselnden Sprüchen. Selten verrät sie einen Hinweis | Hinweise |
| 8 | **Goldene Sternschnuppe** | 1 von 1 000 Sternschnuppen ist golden | Badge + Deko |
| 9 | **Saison-Geheimnisse** | Nur zu bestimmten Zeiten, z. B. ein Schneemann im Dezember | Badge |

Neue Geheimnisse lassen sich mit Updates einfach nachliefern. Das gibt einen Grund, nach jedem
Update wieder reinzuschauen.

## 7. ⚖️ Fair bleiben (bewusste Grenzen)

Das Ziel: Die Leute **kommen gern wieder**, weil es Spaß macht, und nicht, weil sie nicht aufhören
können. Das hat auch einen praktischen Grund. Ein großer Teil der Roblox-Spieler ist minderjährig,
Roblox hat strenge Regeln zur Monetarisierung, und Eltern wie Spieler merken Abzocke schnell.
Das gibt schlechte Bewertungen und die Spieler sind weg.

Deshalb nicht im Spiel:
- **Keine bezahlten Zufallsboxen** (Lootboxen). Alles mit Zufall aus Abschnitt 5.3 ist kostenlos.
- **Keine Strafen fürs Nicht-Einloggen.** Kein Streak, der verfällt, keine „deine Fabrik geht kaputt“-Mechanik.
- **Kein Zeitdruck bei Käufen mit Robux.** Kein „nur noch 5 Minuten!“, keine Fake-Knappheit.
- **Pausen werden belohnt:** Offline-Einnahmen machen das Wiederkommen schön, statt Dauer-Grinden
  zu erzwingen.

## 8. Technische Kernentscheidungen

1. **Server-autoritativ.** Geld, Käufe, Rebirth und alle Zufallsereignisse entscheidet nur der
   Server. Der Client schickt nie Preise oder Beträge, er stellt höchstens Anfragen wie „Rebirth bitte“.
2. **Einkommen ist abstrakt, die Drops sind nur Optik.** Der Server rechnet das Einkommen pro
   Tick aus, ohne physikalische Teile. Der **Client** spawnt die fallenden Rohstoffe auf dem
   Band nur lokal als Effekt. Ist ein Drop golden, würfelt das der Server aus und sagt dem Client,
   dass er einen goldenen zeigen soll. Bei 6 Spielern mit je 10 Erzeugern spart das hunderte
   physikalische Parts und macht Exploits über „Teile klauen“ unmöglich.
3. **Pads, Kisten und Geheimnisse ohne Remote.** Berühren und Anklicken wertet der Server direkt
   aus (`Touched` / `ClickDetector` + Debounce + Besitzer- und Abstands-Check). Kein RemoteEvent
   heißt auch keine Angriffsfläche.
4. **Teile = Templates.** Jedes kaufbare Teil ist ein Model in
   `ServerStorage/PlotTemplate/Items/<ItemId>` und wird beim Kauf in die Insel geklont.
   Beim Join baut der Server die Insel aus den gespeicherten `ItemId`s neu auf.
5. **Eine Einstiegsdatei pro Seite.** Genau ein `Script` und ein `LocalScript`, alles andere sind
   ModuleScripts mit Zwei-Phasen-Start (`init()` für alle, danach `start()` für alle). Kein `_G`.
6. **`--!strict` überall**, gemeinsame Typen in `shared/Types.luau`.
7. **Juice an einer Stelle.** Alle Effekte (Hochzählen, Ploppen, Münzflug, Vibration) liegen in
   einem Client-Modul `Juice.luau`, damit sich das Spielgefühl überall gleich anfühlt.

## 9. Das Gerüst (Ordnerstruktur, Rojo)

Code wird mit **Rojo** aus dem Repo nach Studio synchronisiert. Map, Inseln und Models werden in
Studio gebaut und als Place-Datei gesichert (nicht über Rojo).

```text
roblox/
├── PLAN.md                     ← dieses Dokument
├── default.project.json        Rojo-Mapping (src → Studio-Services)
├── wally.toml                  Pakete (z. B. Signal, ProfileStore, TestEZ)
├── selene.toml / stylua.toml   Linter & Formatter
└── src/
    ├── shared/                 → ReplicatedStorage.Shared   (Client darf alles lesen!)
    │   ├── Types.luau            Profil-, Item- und Remote-Payload-Typen
    │   ├── Remotes.luau          die EINE Liste aller Remote-Namen
    │   ├── Net.luau              Wrapper: Net.on / Net.fire (+ Rate-Limit-Middleware)
    │   ├── Config/
    │   │   ├── Economy.luau      Kurven, Kauf-Takt, Rebirth-Werte, Tick-Rate
    │   │   ├── Items.luau        Katalog: id, Name, Preis, requires, kind, value
    │   │   ├── Luck.luau         Chancen: goldene Drops, Glückskauf, Kisten, Sternschnuppen
    │   │   ├── Rewards.luau      Tagesbelohnungen, Offline-Deckel, Freundes-Bonus
    │   │   └── Secrets.luau      Liste der Geheimnisse: id, Name, Hinweis, BadgeId
    │   └── Util/
    │       ├── Formulas.luau     Preis-, Einkommen- und Rebirth-Formeln (pure, testbar)
    │       └── Format.luau       1.2K / 3.4M / 5.6B Zahlenformat
    ├── server/                 → ServerScriptService.Server
    │   ├── init.server.luau      Bootstrap (lädt Systems, init → start)
    │   └── Systems/
    │       ├── PlayerData.luau   Laden/Speichern, Session-Lock, Autosave, BindToClose
    │       ├── Plots.luau        Insel zuweisen/freigeben, Insel aus Profil aufbauen, Meilenstein-Deko
    │       ├── Purchases.luau    Kauf-Pads auswerten, Teile klonen, Glückskauf, Signal ItemPurchased
    │       ├── Production.luau   Einkommens-Tick → Kasse füllen, goldene/Regenbogen-Drops würfeln
    │       ├── Collector.luau    Kasse leeren beim Drüberlaufen
    │       ├── Rebirth.luau      Prüfen, zurücksetzen, Multiplikator erhöhen
    │       ├── WorldEvents.luau  Sternschnuppen-Regen, Himmelskisten, Saison-Events nach Datum
    │       ├── Rewards.luau      Offline-Einnahmen, 7-Tage-Kalender
    │       ├── Secrets.luau      Easter Eggs erkennen, Badges vergeben, Sammelbuch
    │       ├── Social.luau       Likes, Krone, Freundes-Bonus, Server-Ansagen
    │       ├── Leaderstats.luau  leaderstats + globales Leaderboard
    │       └── DevCheats.luau    nur in Studio aktiv: Geld setzen, Events/Geheimnisse auslösen (QA)
    └── client/                 → StarterPlayerScripts.Client
        ├── init.client.luau      Bootstrap
        └── Controllers/
            ├── Juice.luau        gemeinsame Effekte: Hochzählen, Ploppen, Münzflug, Konfetti, Vibration
            ├── HUD.luau          Cash, Einkommen/s, Fortschrittsbalken, Insel-%, Rebirth-Balken
            ├── PadVisuals.luau   Pads einfärben, Glitzern + „Ding“ wenn leistbar
            ├── DropVisuals.luau  lokale Fake-Drops auf den Förderbändern (normal/golden/Regenbogen)
            ├── EventFX.luau      Sternschnuppen, Himmelskiste, Saison-Deko
            ├── WelcomeBack.luau  Offline-Einnahmen-Popup, Tageskalender
            ├── DiscoveryBook.luau Sammelbuch mit ???-Feldern
            ├── RebirthUI.luau    Bestätigungsdialog
            └── Notify.luau       Toasts und Server-Ansagen
```

> Hinweis: Der CI-Workflow muss unter `.github/workflows/` im **Repo-Root** liegen, nicht in
> `roblox/`, sonst führt GitHub ihn nicht aus.

### Studio-seitige Struktur (manuell gebaut)

```text
Workspace/
├── Plots/
│   └── Plot1 … Plot6          leere Insel + Attribute: PlotId, OwnerUserId
└── Secrets/                   Ente, verlorene Insel, roter Knopf, Statuen …
                               (Attribut SecretId, Logik steckt in Secrets.luau)
ServerStorage/
└── PlotTemplate/
    ├── Items/<ItemId>         ein Model pro kaufbarem Teil (+ zugehöriges Pad)
    └── Milestones/            Deko für 25 / 50 / 75 / 100 %
ReplicatedStorage/
└── Assets/                    Drop-Meshes, Sounds, Partikel, Konfetti (Client braucht sie)
```

## 10. Datenmodell (Profil v1)

```text
Profile {
  version:      1                  ← für spätere Migrationen
  cash:         number
  totalEarned:  number             ← fürs Leaderboard
  rebirths:     number
  purchased:    { [ItemId]: true } ← Set der gekauften Teile
  discovered:   { [SecretId]: true } ← Sammelbuch
  daily:        { day: number, lastClaim: number }
  firsts:       { [string]: true } ← schon gesehene „erstes Mal“-Momente (1K, 1M, …)
  stats:        { playTime, joins, goldenDrops, buttonPresses }
  settings:     { music, sfx, vibration }
  lastSeen:     number (os.time)   ← für Offline-Einnahmen
}
```

- **Speichern:** Session-Lock (kein Doppel-Join-Dupe), Autosave alle 120 s, Speichern beim
  Verlassen und in `BindToClose`, Retries mit Backoff.
- **Offen:** fertige Library (ProfileStore) oder selbst gebaut (siehe unten).

## 11. Remotes (komplette Liste)

| Name | Richtung | Payload | Server-Check |
| --- | --- | --- | --- |
| `StateSnapshot` | Server → Client | cash, income/s, rebirths, purchased, discovered | – |
| `CashChanged` | Server → Client | neuer Wert, Grund (kassiert / Kauf / Bonus) | – |
| `LuckyDrop` | Server → Client | Art (golden/Regenbogen), Erzeuger-Id | – |
| `WorldEvent` | Server → Client | Event-Typ, Start/Ende | – |
| `Discovery` | Server → Client | SecretId | – |
| `Notify` | Server → Client | Text, Typ | – |
| `RequestRebirth` | Client → Server | (nichts) | Rate-Limit, genug Cash, Insel voll? |
| `ClaimDaily` | Client → Server | (nichts) | Rate-Limit, heute schon abgeholt? |
| `LikePlot` | Client → Server | PlotId | Rate-Limit, nicht die eigene Insel, 1× pro Insel und Tag |

Käufe, Kassieren, Sterne, Kisten und Geheimnisse brauchen **kein** Remote, das läuft über
Touch/Klick auf dem Server.

## 12. Sicherheit & Performance (Checkliste)

- [ ] Kein Client-Wert wird als Wahrheit übernommen (Preise, Beträge, ItemIds nur gegen Config prüfen)
- [ ] Jeder Remote-Handler geht durch Rate-Limit + Typ-Validierung in `Net.luau`
- [ ] Touch-/Klick-Handler prüfen: gehört die Insel diesem Spieler? Steht er nah genug dran? Debounce
- [ ] Zufall nur auf dem Server würfeln (`Random.new()` serverseitig)
- [ ] Badges nur vom Server vergeben, nachdem das Geheimnis serverseitig erkannt wurde
- [ ] `DevCheats` nur mit `RunService:IsStudio()` aktiv
- [ ] StreamingEnabled an; fremde Inseln dürfen beim Client entladen werden
- [ ] Alle Connections werden beim Verlassen und Rebirth sauber getrennt (keine Leaks)
- [ ] Production-Tick: ein Loop für alle Spieler, nicht ein Loop pro Erzeuger
- [ ] Partikel und Fake-Drops haben ein Limit pro Client (Handys!)

## 13. Tooling & Tests

- **Rojo** (Code-Sync), **Wally** (Pakete), **Selene** (Lint), **StyLua** (Format)
- **GitHub Actions:** Lint + Format-Check bei jedem Push
- **Unit-Tests (TestEZ)** für alles in `shared/Util/` (Formeln sind pure Funktionen)
- **Playtests** in Studio mit 2–3 lokalen Clients (Insel-Zuweisung, Speichern, Rebirth, Events)
- **Gefühls-Test:** Leute spielen lassen, ohne etwas zu erklären, und zuschauen, wann sie lächeln
  und wann sie sich langweilen. Daraus wird der Kauf-Takt nachjustiert.

## 14. Meilensteine

| # | Ziel | Fertig, wenn … |
| --- | --- | --- |
| **M0** | Setup | Rojo verbindet, CI läuft, leerer Bootstrap startet ohne Fehler |
| **M1** | Spielbarer Loop + Basis-Juice | 1 Insel, 5 Teile, Geld fließt, Kasse funktioniert, Kaufen fühlt sich gut an |
| **M2** | Speichern | Rejoin stellt Geld und Insel exakt wieder her |
| **M3** | Multiplayer + Content | 6 Inseln, ~30 Teile, Meilenstein-Deko, keine Konflikte zwischen Spielern |
| **M4** | Rebirth + Balancing | erster Durchlauf ~45–60 min, Rebirth fühlt sich lohnend an |
| **M5** | Überraschungen | goldene Drops, Sternschnuppen, Himmelskisten, Offline-Einnahmen, Tageskalender |
| **M6** | Geheimnisse + Sozial | Sammelbuch, die ersten 5 Easter Eggs mit Badges, Likes, Freundes-Bonus |
| **M7** | Launch | Icon, Thumbnails, Beschreibung, Mobile getestet, Release |

Reihenfolge ist bewusst: **erst Loop, dann Speichern, dann Content, dann Überraschungen.**
Basis-Juice kommt aber schon in M1, weil man ohne ihn nicht beurteilen kann, ob der Loop Spaß macht.

## 15. ❓ Offene Entscheidungen

1. **Name:** *Sky Island Factory* oder was anderes?
2. **Spieler pro Server:** 6 (Standard) oder 8?
3. **Speichern:** ProfileStore (bewährt, weniger Code) oder selbst gebaut (mehr Kontrolle, mehr Risiko)?
   → Empfehlung: **ProfileStore**
4. **Monetarisierung:** Gamepässe von Anfang an mitplanen oder erst nach dem Launch?
5. **Plattform-Fokus:** Mobile zuerst (größere Buttons, Pads statt Tastatur) oder PC?
6. **Team:** Baust du die Map/Models in Studio selbst, oder brauchen wir Platzhalter-Models aus Code?
7. **Easter Eggs:** Welche aus Abschnitt 6 gefallen dir, welche fliegen raus, hast du eigene Ideen?
