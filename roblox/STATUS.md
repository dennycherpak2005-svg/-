# 🛠️ Stand & Übergabe (für die lokale Weiterarbeit)

> Stand: 20.12.2026 · Branch `claude/eager-cannon-1u34fw` · Plan: [`PLAN.md`](PLAN.md)

## Kurzfassung

| Meilenstein | Status |
| --- | --- |
| **Planung** (PLAN.md, alle Entscheidungen) | ✅ fertig |
| **M0 Setup** (Rojo, Wally, Selene, StyLua, Rokit, CI) | ✅ fertig |
| **M2 Speichern** (ProfileStore) | ✅ geschrieben, **noch nicht in Studio getestet** |
| **M1 Spielbarer Loop**: Server | ✅ geschrieben, **noch nicht in Studio getestet** |
| **M1 Spielbarer Loop**: Client (HUD, Effekte) | ❌ **fehlt noch**, das ist der nächste Schritt |

Ohne Client-Teil läuft das Spiel schon, aber ohne HUD und Effekte: Inseln, Pads,
Kaufen, Geld in der Kasse und Speichern funktionieren über den Server. Den
Kontostand sieht man vorerst in der Spielerliste (leaderstats).

## Lokal starten

Im Ordner `roblox/`:

```bash
rokit install
```

```bash
wally install
```

```bash
rojo serve
```

Dann in Roblox Studio eine leere Baseplate öffnen, im **Rojo-Plugin** auf *Connect*
klicken und Play drücken.

- `wally install` muss **vor** `rojo serve` laufen, sonst fehlt der Ordner `ServerPackages`
  (ProfileStore) und Rojo meldet einen Fehler.
- Ohne Studio-API-Zugriff speichert ProfileStore nicht und sagt das in der Ausgabe. Zum Testen
  des Speicherns: *Game Settings → Security → Enable Studio Access to API Services*
  (dafür muss der Place veröffentlicht sein).
- Die Baseplate stört nicht: Inseln und Lobby schweben auf Höhe 60.

## Was im Code steckt

```text
roblox/
├── default.project.json   Rojo-Mapping (Shared, Server, ServerPackages, Client), StreamingEnabled an
├── wally.toml             ProfileStore (lm-loleris/profilestore@1.0.3)
├── rokit.toml             feste Tool-Versionen (Rojo 7.8.1, Selene 0.33.0, StyLua 2.7.0, Wally 0.3.2)
├── selene.toml / stylua.toml
└── src/
    ├── shared/
    │   ├── Types.luau            ItemDef, PlayerData (Profil v1), Hilfstypen
    │   ├── Remotes.luau          Remote-Liste: Collected, Notify (Server → Client)
    │   ├── Net.luau              RemoteEvent-Wrapper, Rate-Limit für Client → Server
    │   ├── Config/Economy.luau   Startgeld 30, Preis = 10 × 1,75^Index, Kasse fasst 10 min Einkommen
    │   ├── Config/Items.luau     16 Starter-Teile mit Platzhalter-Layout, feste Kauf-Reihenfolge
    │   └── Util/                 Formulas (pure), Format (1.2K/3.4M), Signal
    ├── server/
    │   ├── init.server.luau      Bootstrap: init() für alle Systeme, dann start()
    │   └── Systems/
    │       ├── PlayerData.luau   ProfileStore: Session-Lock, Reconcile, Migrationen, Loaded/Releasing-Signale
    │       ├── Wallet.luau       einziger Ort für Geldänderungen, Player-Attribut "Cash"
    │       ├── Leaderstats.luau  Cash in der Spielerliste
    │       ├── Placeholders.luau baut 6 Inseln im Kreis, Lobby und Platzhalter-Models aus Code
    │       ├── Plots.luau        Insel zuweisen/freigeben, gekaufte Teile wieder aufbauen, Teleport
    │       ├── Purchases.luau    Kauf-Pads per Touch (kein Remote), alle Prüfungen auf dem Server
    │       ├── Production.luau   Einkommens-Tick (1 s) → Kasse, Attribut "Income" am Player
    │       └── Collector.luau    Kasse leeren beim Drüberlaufen, feuert "Collected"
    └── client/
        ├── init.client.luau      Bootstrap (gleiches Muster)
        └── Controllers/          ← LEER, hier geht es weiter
```

**So kommt der Zustand beim Client an** (für den Client-Teil wichtig):

| Was | Wo |
| --- | --- |
| Geld | Player-Attribut `Cash` |
| Einkommen/s | Player-Attribut `Income` |
| eigene Insel | Player-Attribut `PlotId`, Insel-Model `Workspace.Plots.Plot<N>` mit Attributen `PlotId`, `OwnerUserId` |
| Kasse | Teil `Collector` der Insel, Attribute `Stored` und `Capacity` |
| Kauf-Pads | Ordner `Pads` der Insel, jedes Pad hat `ItemId` und `Price` |
| gekaufte Teile | Ordner `Items` der Insel, Attribute `ItemId`, `Kind`, `Fresh` (true = gerade gekauft), bei Droppern `DropInterval`, `DropColor` |
| Dropper-Auslass / Band | Attachment `Outlet` im Dropper, Attachments `Start`/`End` im Förderband |
| Momente | Remote `Collected(amount)`, Remote `Notify(text, kind)` |

## Nächste Schritte

1. **Client-Controller schreiben** (`src/client/Controllers/`), wie in PLAN.md Abschnitt 10:
   - `ClientState`: Attribute lesen, eigene Insel finden (mit StreamingEnabled kann sie später ankommen)
   - `HUD`: Cash mit Hochzählen, Einkommen/s, Fortschrittsbalken zum günstigsten Pad (mobile-first: Scale-UI, große Schrift)
   - `Juice`: Hochzählen, Ploppen, Konfetti (ParticleEmitter:Emit), Sounds, schwebender Text
   - `PadVisuals`: Pads einfärben (leistbar/zu teuer), Glitzern + „Ding“ wenn leistbar
   - `DropVisuals`: Fake-Drops vom `Outlet` aufs Band bis `End`, mit Obergrenze
   - `BuildFX`: Effekt, wenn ein Teil mit `Fresh = true` erscheint
   - `CollectFX` + `CollectorDisplay`: „+$X“, Münzen ins HUD, Anzeige „$123 / $1.2K“ und „FULL!“
   - `Notify`: Toasts für das Remote `Notify`
2. **In Studio testen**: Insel-Zuweisung, Kaufen, Kasse, Rejoin (Speichern), 2 Spieler per *Test → Local Server*.
3. **Prüfen**: `stylua --check src` und `selene src` (lokal, siehe unten) und den Reviewer laufen lassen.
4. Danach weiter mit **M3** (6 Inseln voll, ~30 Teile, Meilenstein-Deko) laut PLAN.md.

## Was schon geprüft ist und was nicht

- ✅ Code ist mit StyLua formatiert (`stylua --check src` ist sauber).
- ✅ Wirtschaft per Simulation abgestimmt: erste Käufe alle 20–40 s, später 2–4 min, alle 16 Teile in ~24 min.
- ❌ **Selene** lief in der Cloud nicht (die Roblox-API-Daten ließen sich dort nicht laden). Lokal einfach `selene src`.
- ✅ **Typprüfung** (`--!strict`) mit luau-lsp und den Roblox-Typdefinitionen: **0 Fehler**
  (inklusive ProfileStore). Lokal z. B. mit der Luau-LSP-Extension in VS Code, vorher
  `rojo sourcemap --output sourcemap.json` ausführen.
- ❌ **Nichts davon lief schon in Roblox Studio.** Mit kleinen Fehlern beim ersten Start ist zu rechnen.

## Entscheidungen beim Bauen (nicht in PLAN.md)

- **Spieltexte sind auf Englisch** (Name ist englisch, globales Publikum, Roblox übersetzt automatisch).
  Kommentare im Code sind auf Deutsch.
- **Zustand über Attribute statt Remotes** (robuster, wenn der Client später lädt). Abschnitt 12 in
  PLAN.md listet noch `StateSnapshot`/`CashChanged`, das ist dadurch ersetzt.
- **Kasse hat ein Limit** von 10 Minuten Einkommen („Kasse voll“), damit Kassieren ein Grund zum
  Wiederkommen bleibt. Wert in `Config/Economy.luau`.
- **CI** (`.github/workflows/roblox-ci.yml` im Repo-Root) installiert StyLua/Selene per `cargo` und läuft
  bei Pushes auf `main` und bei Pull Requests, die `roblox/` ändern.
