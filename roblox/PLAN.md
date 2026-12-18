# 🏝️ Roblox-Tycoon – Projektplan

> **Status:** Nur Planung. Noch kein Code, noch kein Studio-Place.
> **Arbeitstitel:** *Sky Island Factory* (Name & Thema noch offen, siehe [Offene Entscheidungen](#-offene-entscheidungen))

---

## 1. Pitch

Jeder Spieler bekommt eine eigene **schwebende Insel**. Darauf baut er Schritt für Schritt
eine Fabrik: **Erzeuger** spucken Rohstoffe aus, **Förderbänder** bringen sie zu
**Veredlern**, die den Wert erhöhen, und am Ende landet das Geld in der **Kasse**.
Mit dem Geld kauft man die nächsten Teile, bis die Insel voll ist. Dann folgt der
**Rebirth**: alles zurücksetzen und mit einem dauerhaften Multiplikator neu starten.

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
- **Speicherung**: Geld und gekaufte Teile bleiben erhalten

### Version 1.1
- Rebirth mit Multiplikator
- Globales Leaderboard (OrderedDataStore)
- Sounds, Partikel und „Juice“ beim Kaufen und Kassieren
- Tutorial-Pfeil zum nächsten günstigsten Pad

### Später (Ideen-Pool, nicht festgelegt)
- Gamepässe (z. B. 2× Cash, Auto-Kasse) und Developer Products
- Tägliche Belohnungen, kleine Quests
- Helfer-NPCs oder Pets mit Boni
- Zweite Insel-Zone / Biome
- Zeitlich begrenzte Events

## 4. Ökonomie & Progression (Startwerte, werden gebalanced)

| Größe | Formel / Wert | Kommentar |
| --- | --- | --- |
| Preis eines Teils | `Basis × 1,15^Index` | exponentiell, klassische Tycoon-Kurve |
| Einkommen/s | `Σ(Erzeuger-Wert) × Veredler-Mult × Rebirth-Mult × Pass-Mult` | wird **nur auf dem Server** berechnet |
| Rebirth-Kosten | `1 000 000 × 2^Rebirths` | |
| Rebirth-Multiplikator | `1 + 0,5 × Rebirths` | |
| Ziel: Insel voll | ~45–60 min beim ersten Durchlauf | danach jeder Durchlauf schneller |

Alle Zahlen stehen später zentral in `shared/Config/`, damit Balancing nur eine Stelle betrifft.

## 5. Technische Kernentscheidungen

1. **Server-autoritativ.** Geld, Käufe und Rebirth entscheidet nur der Server. Der Client
   schickt nie Preise oder Beträge, er stellt höchstens Anfragen wie „Rebirth bitte“.
2. **Einkommen ist abstrakt, die Drops sind nur Optik.** Der Server rechnet das Einkommen pro
   Tick aus, ohne physikalische Teile. Der **Client** spawnt die fallenden Rohstoffe auf dem
   Band nur lokal als Effekt. Bei 6 Spielern mit je 10 Erzeugern spart das hunderte
   physikalische Parts und macht Exploits über „Teile klauen“ unmöglich.
3. **Kauf-Pads ohne Remote.** Das Berühren eines Pads wertet der Server direkt aus
   (`Touched` + Debounce + Besitzer-Check + „Vorgänger gekauft?“ + „Genug Geld?“).
   Kein RemoteEvent heißt auch keine Angriffsfläche.
4. **Teile = Templates.** Jedes kaufbare Teil ist ein Model in
   `ServerStorage/PlotTemplate/Items/<ItemId>` und wird beim Kauf in die Insel geklont.
   Beim Join baut der Server die Insel aus den gespeicherten `ItemId`s neu auf.
5. **Eine Einstiegsdatei pro Seite.** Genau ein `Script` und ein `LocalScript`, alles andere sind
   ModuleScripts mit Zwei-Phasen-Start (`init()` für alle, danach `start()` für alle). Kein `_G`.
6. **`--!strict` überall**, gemeinsame Typen in `shared/Types.luau`.

## 6. Das Gerüst (Ordnerstruktur, Rojo)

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
    │   │   ├── Economy.luau      Kurven, Rebirth-Werte, Tick-Rate
    │   │   └── Items.luau        Katalog: id, Name, Preis, requires, kind, value
    │   └── Util/
    │       ├── Formulas.luau     Preis-, Einkommen- und Rebirth-Formeln (pure, testbar)
    │       └── Format.luau       1.2K / 3.4M / 5.6B Zahlenformat
    ├── server/                 → ServerScriptService.Server
    │   ├── init.server.luau      Bootstrap (lädt Systems, init → start)
    │   └── Systems/
    │       ├── PlayerData.luau   Laden/Speichern, Session-Lock, Autosave, BindToClose
    │       ├── Plots.luau        Insel zuweisen/freigeben, Insel aus Profil aufbauen
    │       ├── Purchases.luau    Kauf-Pads auswerten, Teile klonen, Signal ItemPurchased
    │       ├── Production.luau   Einkommens-Tick → Kasse füllen
    │       ├── Collector.luau    Kasse leeren beim Drüberlaufen
    │       ├── Rebirth.luau      Prüfen, zurücksetzen, Multiplikator erhöhen
    │       ├── Leaderstats.luau  leaderstats + globales Leaderboard
    │       └── DevCheats.luau    nur in Studio aktiv: Geld setzen, Rebirth erzwingen (QA)
    └── client/                 → StarterPlayerScripts.Client
        ├── init.client.luau      Bootstrap
        └── Controllers/
            ├── HUD.luau          Cash, Einkommen/s, Rebirth-Button
            ├── PadVisuals.luau   Pads einfärben (leistbar / zu teuer / gesperrt)
            ├── DropVisuals.luau  lokale Fake-Drops auf den Förderbändern
            ├── RebirthUI.luau    Bestätigungsdialog
            └── Notify.luau       Toasts („+12.5K kassiert!“)
```

> Hinweis: Der CI-Workflow muss unter `.github/workflows/` im **Repo-Root** liegen, nicht in
> `roblox/`, sonst führt GitHub ihn nicht aus.

### Studio-seitige Struktur (manuell gebaut)

```text
Workspace/
└── Plots/
    ├── Plot1 … Plot6          leere Insel + Attribute: PlotId, OwnerUserId
ServerStorage/
└── PlotTemplate/
    └── Items/<ItemId>         ein Model pro kaufbarem Teil (+ zugehöriges Pad)
ReplicatedStorage/
└── Assets/                    Drop-Meshes, Sounds, Partikel (Client braucht sie)
```

## 7. Datenmodell (Profil v1)

```text
Profile {
  version:      1                  ← für spätere Migrationen
  cash:         number
  totalEarned:  number             ← fürs Leaderboard
  rebirths:     number
  purchased:    { [ItemId]: true } ← Set der gekauften Teile
  stats:        { playTime, joins }
  settings:     { music, sfx }
  lastSeen:     number (os.time)
}
```

- **Speichern:** Session-Lock (kein Doppel-Join-Dupe), Autosave alle 120 s, Speichern beim
  Verlassen und in `BindToClose`, Retries mit Backoff.
- **Offen:** fertige Library (ProfileStore) oder selbst gebaut (siehe unten).

## 8. Remotes (komplette Liste)

| Name | Richtung | Payload | Server-Check |
| --- | --- | --- | --- |
| `StateSnapshot` | Server → Client | cash, income/s, rebirths, purchased | – |
| `CashChanged` | Server → Client | neuer Wert | – |
| `RequestRebirth` | Client → Server | (nichts) | Rate-Limit, genug Cash, Insel voll? |
| `Notify` | Server → Client | Text, Typ | – |

Käufe und Kassieren brauchen **kein** Remote, das läuft über Touch auf dem Server.

## 9. Sicherheit & Performance (Checkliste)

- [ ] Kein Client-Wert wird als Wahrheit übernommen (Preise, Beträge, ItemIds nur gegen Config prüfen)
- [ ] Jeder Remote-Handler geht durch Rate-Limit + Typ-Validierung in `Net.luau`
- [ ] Touch-Handler prüft: gehört die Insel diesem Spieler? Debounce pro Spieler und Pad
- [ ] `DevCheats` nur mit `RunService:IsStudio()` aktiv
- [ ] StreamingEnabled an; fremde Inseln dürfen beim Client entladen werden
- [ ] Alle Connections werden beim Verlassen und Rebirth sauber getrennt (keine Leaks)
- [ ] Production-Tick: ein Loop für alle Spieler, nicht ein Loop pro Erzeuger

## 10. Tooling & Tests

- **Rojo** (Code-Sync), **Wally** (Pakete), **Selene** (Lint), **StyLua** (Format)
- **GitHub Actions:** Lint + Format-Check bei jedem Push
- **Unit-Tests (TestEZ)** für alles in `shared/Util/` (Formeln sind pure Funktionen)
- **Playtests** in Studio mit 2–3 lokalen Clients (Insel-Zuweisung, Speichern, Rebirth)

## 11. Meilensteine

| # | Ziel | Fertig, wenn … |
| --- | --- | --- |
| **M0** | Setup | Rojo verbindet, CI läuft, leerer Bootstrap startet ohne Fehler |
| **M1** | Spielbarer Loop | 1 Insel, 5 Teile, Geld fließt, Kasse funktioniert |
| **M2** | Speichern | Rejoin stellt Geld und Insel exakt wieder her |
| **M3** | Multiplayer + Content | 6 Inseln, ~30 Teile, keine Konflikte zwischen Spielern |
| **M4** | Rebirth + Balancing | erster Durchlauf ~45–60 min, Rebirth fühlt sich lohnend an |
| **M5** | Polish | Sounds, Effekte, Tutorial-Pfeil, Mobile-UI getestet |
| **M6** | Launch | Icon, Thumbnails, Beschreibung, optional Gamepässe, Release |

Reihenfolge ist bewusst: **erst Loop, dann Speichern, dann Content.** Content auf einem
wackeligen Fundament baut man sonst doppelt.

## 12. ❓ Offene Entscheidungen

1. **Thema & Name:** Schwebende Insel-Fabrik? Oder lieber z. B. Food-Truck, Weltraum-Mine,
   Monster-Zoo …?
2. **Spieler pro Server:** 6 (Standard) oder 8?
3. **Speichern:** ProfileStore (bewährt, weniger Code) oder selbst gebaut (mehr Kontrolle, mehr Risiko)?
   → Empfehlung: **ProfileStore**
4. **Monetarisierung:** Gamepässe von Anfang an mitplanen oder erst nach dem Launch?
5. **Plattform-Fokus:** Mobile zuerst (größere Buttons, Pads statt Tastatur) oder PC?
6. **Team:** Baust du die Map/Models in Studio selbst, oder brauchen wir Platzhalter-Models aus Code?
