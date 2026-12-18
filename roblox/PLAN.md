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
- Zusammen spielen: Freundes-Bonus, Server-Ziele, Inseln besuchen und liken (siehe 5.5)
- Freunde einladen mit Belohnung für beide Seiten (siehe 5.6)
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

### 5.5 Zusammen spielen
Wer mit anderen spielt, soll das sofort merken:

| Mechanik | Wie es funktioniert | Belohnung |
| --- | --- | --- |
| **Freundes-Bonus** | Roblox-Freunde im selben Server | +10 % Einkommen pro Freund, max. +30 %, im HUD sichtbar („👥 +20 %“) |
| **Server-Ziel** | Beim Sternschnuppen-Regen sammeln alle zusammen, z. B. „50 Sterne“ | Ziel erreicht → alle bekommen 2 min ×2 statt 60 s |
| **Besuch** | Die Insel eines Freundes besuchen, 1× pro Tag und Freund | kleiner Cash-Bonus für **beide** |
| **Likes & Krone** | Inseln anderer Spieler im Spiel liken | Insel mit den meisten Likes im Server trägt eine Krone |
| **Zu-zweit-Geheimnis** | Zwei Druckplatten auf der Spawn-Insel gleichzeitig betreten (neuer Vorschlag, Easter Egg #10) | Badge für beide |
| **Server-Ansagen** | Regenbogen-Drops, Rebirths, gefundene Geheimnisse | Anerkennung vor allen anderen |

Je voller der Server, desto mehr passiert. Das ist der Grund, mit mehreren zu spielen, statt allein.

### 5.6 Freunde einladen & teilen
**Grundregel:** Belohnt wird erst, wenn der Freund **wirklich ins Spiel kommt und spielt**, nicht
schon beim Klick auf „Teilen“. Nur das lässt sich sicher prüfen, sonst könnte jeder den Button
spammen.

**So läuft es technisch:**
1. Im HUD gibt es einen Button **„Freunde einladen 🎁“**. Der öffnet das offizielle
   Roblox-Einladungsfenster (`SocialService:PromptGameInvite` mit `ExperienceInviteOptions`).
2. Roblox hat ein **offizielles Freundes-Empfehlungssystem**. Kommt jemand über eine Einladung
   ins Spiel, steht in `Player:GetJoinData().ReferredByPlayerId` die User-ID des Einladers.
   Voraussetzung laut Roblox: Das Spiel ist mindestens **1 Tag live** und verstößt nicht gegen die
   Community Standards. Testen lässt sich das also erst nach dem Veröffentlichen.
   Laut Roblox wird das Feld bei allen Einladungsarten gesetzt. Ob das auch für Links gilt, die
   jemand per WhatsApp, Discord & Co. teilt, testen wir beim Soft-Launch.
3. Der Server prüft die Bedingungen (siehe unten) und vergibt die Belohnung.
4. Ist der Einlader gerade in einem anderen Server oder offline, landet die Belohnung in einem
   eigenen DataStore `PendingReferrals`. Er bekommt sie beim nächsten Join mit einem großen
   „Dein Freund ist da! 🎉“-Popup, oder sofort über MessagingService, wenn er online ist.

**Belohnungen:**

| Wer | Wann | Belohnung |
| --- | --- | --- |
| Eingeladener (neu) | beim ersten Join | Startpaket: 10 min ×2 Einkommen + exklusive Deko „Freundschafts-Brücke“ |
| Einlader | wenn der Freund 5 min gespielt hat | Cash-Bonus (skaliert mit seinem Einkommen) + Toast |
| Einlader | 1 / 3 / 5 / 10 Freunde gebracht | stufenweise exklusive Deko (Laterne → Statue → Leuchtturm → Regenbogen-Tor) + Badge |

**Gegen Missbrauch:**
- Ein Eingeladener zählt nur, wenn er **neu** im Spiel ist (noch kein Profil) und **mindestens
  5 min** gespielt hat. Das bremst Zweit-Accounts, die nur kurz reinspringen.
- Jede Person zählt pro Einlader nur **einmal**, maximal **5 bezahlte Einladungen pro Tag**.
- Sich selbst einladen geht nicht (User-ID-Check).

**Was wir nicht belohnen:** Likes oder Favoriten für das Spiel auf Roblox. Nach Aussagen im
Roblox-Entwicklerforum ist das wahrscheinlich gegen die Regeln, offiziellen Text dazu haben
wir noch nicht. Vor dem Einbau prüfen und bis dahin weglassen.

## 6. 🥚 Easter Eggs & Geheimnisse

> ✅ Alle 9 Ideen sind abgesegnet.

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
- **Einladen ohne Druck:** Nur ein Button, kein „Lade 3 Freunde ein, sonst geht's nicht weiter“.
  Wer allein spielt, kommt genauso durch, nur ohne die Extras.
- **Ehrliche Werbung:** Icon, Thumbnails und Ads zeigen das echte Spiel. Nie „Gratis Robux“ oder
  Dinge, die es im Spiel nicht gibt (siehe Abschnitt 15).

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
    │   │   ├── Rewards.luau      Tagesbelohnungen, Offline-Deckel
    │   │   ├── Secrets.luau      Liste der Geheimnisse: id, Name, Hinweis, BadgeId
│   │   └── Social.luau       Freundes-Bonus, Server-Ziele, Einladungs-Belohnungen und -Limits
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
    │       ├── Social.luau       Likes, Krone, Freundes-Bonus, Besuche, Server-Ziele, Ansagen
│       ├── Referrals.luau    Einladungen auswerten (ReferredByPlayerId), Anti-Missbrauch, PendingReferrals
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
            ├── Friends.luau      Einladen-Button (PromptGameInvite), Freundes-Bonus-Anzeige, „Dein Freund ist da!“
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
  referrals:    { referredBy: number?, starterClaimed: boolean,
                  invited: { [UserId]: true }, paidToday: number, paidDay: number }
  visits:       { [UserId]: number } ← letzter Besuchs-Bonus pro Freund (Tag)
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
| `ReferralReward` | Server → Client | Art (Startpaket / Freund gebracht / Stufe), Freundesname | – |
| `RequestRebirth` | Client → Server | (nichts) | Rate-Limit, genug Cash, Insel voll? |
| `ClaimDaily` | Client → Server | (nichts) | Rate-Limit, heute schon abgeholt? |
| `LikePlot` | Client → Server | PlotId | Rate-Limit, nicht die eigene Insel, 1× pro Insel und Tag |

Käufe, Kassieren, Sterne, Kisten und Geheimnisse brauchen **kein** Remote, das läuft über
Touch/Klick auf dem Server. Das Einladungsfenster öffnet der Client direkt bei Roblox, die
Belohnung entscheidet trotzdem nur der Server beim Join des Freundes.

## 12. Sicherheit & Performance (Checkliste)

- [ ] Kein Client-Wert wird als Wahrheit übernommen (Preise, Beträge, ItemIds nur gegen Config prüfen)
- [ ] Jeder Remote-Handler geht durch Rate-Limit + Typ-Validierung in `Net.luau`
- [ ] Touch-/Klick-Handler prüfen: gehört die Insel diesem Spieler? Steht er nah genug dran? Debounce
- [ ] Zufall nur auf dem Server würfeln (`Random.new()` serverseitig)
- [ ] Badges nur vom Server vergeben, nachdem das Geheimnis serverseitig erkannt wurde
- [ ] Einladungs-Belohnung nur nach Server-Prüfung: neu im Spiel, 5 min gespielt, nicht selbst eingeladen, Tageslimit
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
| **M6** | Geheimnisse + Zusammen spielen | Sammelbuch, die ersten 5 Easter Eggs mit Badges, Freundes-Bonus, Server-Ziele, Likes |
| **M7** | Soft-Launch | veröffentlicht, Einladungs-System live getestet (geht erst ab 1 Tag live), Kennzahlen aus Abschnitt 15 werden gemessen |
| **M8** | Werbung | Retention-Ziele erreicht, dann Testkampagne und Launch-Push nach Abschnitt 15 |

Reihenfolge ist bewusst: **erst Loop, dann Speichern, dann Content, dann Überraschungen.**
Basis-Juice kommt aber schon in M1, weil man ohne ihn nicht beurteilen kann, ob der Loop Spaß macht.

## 15. 📣 Werbung & Wachstum

**Grundregel:** Werbung bringt Leute ins Spiel, ob sie bleiben, entscheidet das Spiel. Deshalb
erst messen, ob es Spaß macht, und dann Geld ausgeben. Werbung für ein Spiel, das die Leute
nach 2 Minuten wieder verlassen, ist verbranntes Geld.

### 15.1 Kennzahlen, bevor Geld fließt
Diese Werte zeigt das Creator Dashboard (Analytics). Die Ziele sind Faustregeln aus der
Community, keine offiziellen Roblox-Werte.

| Kennzahl | Bedeutung | Ziel vor der ersten Kampagne |
| --- | --- | --- |
| D1-Retention | Anteil der Spieler, die am nächsten Tag wiederkommen | ≥ 20 % |
| D7-Retention | Anteil, der nach 7 Tagen noch spielt | ≥ 5 % |
| Ø Session-Länge | wie lange ein Besuch dauert | ≥ 10 min |
| Erster Kauf | Anteil, der in der ersten Minute etwas kauft | ≥ 90 % |

### 15.2 Werbeformen bei Roblox (Ads Manager)

| Format | Wo es erscheint | Wofür wir es nutzen |
| --- | --- | --- |
| **Sponsored Experiences** | Startseite / Entdecken | Hauptkanal für neue Spieler |
| **Search Ads** | Suchergebnisse | Leute, die gezielt nach „Tycoon“ o. ä. suchen |
| **Immersive Ads** | Plakate, Videos und Portale in anderen Spielen | später, eher für größere Budgets |

- Abgerechnet wird **pro Play**: Jemand klickt die Anzeige, landet auf der Spielseite und startet
  das Spiel innerhalb von 1 Stunde.
- **Kosten** laut Drittanbieter-Guides (mit Roblox-Zahlen von Nov. 2025): ca. **0,007 $ pro Play**
  bei Play-optimierten Kampagnen, ca. **0,019 $ pro Play** bei komplett neuen Spielern.
  100 $ wären also grob **5 000–14 000 Plays**. Vor dem Start im Ads Manager nachprüfen, die Preise
  ändern sich.
- Zum Mindestbudget widersprechen sich die Quellen (von ca. 1 Ad Credit bis 5 $). Das ist für uns
  egal, weil wir sowieso mehr einplanen.

### 15.3 Budget-Plan in Phasen

| Phase | Wann | Budget | Was passiert | Weiter, wenn … |
| --- | --- | --- | --- | --- |
| **0 Vorbereitung** | vor Launch | 0 € | Icon, 3–5 Thumbnails, kurzer Trailer, Beschreibung, Roblox-Gruppe, Discord | alles fertig |
| **1 Soft-Launch** | Woche 1–2 | 0 € | Freunde, Gruppe, Devlog-Clips auf TikTok / YouTube Shorts, Einladungs-System läuft | Kennzahlen aus 15.1 erreicht |
| **2 Testkampagne** | ca. Woche 3 | 50–100 $ | Sponsored Experiences, 10–20 $/Tag für 3–5 Tage, 2–3 Icon-Varianten gegeneinander | Klickrate ok **und** Werbe-Spieler bleiben ähnlich lange wie die anderen |
| **3 Launch-Push** | zusammen mit großem Update/Event | 300–500 $ | 1–2 Wochen Sponsored + Search Ads | Einnahmen pro Spieler ≥ Kosten pro Spieler |
| **4 Skalieren** | nur wenn es sich rechnet | flexibel | Budget erhöhen, solange ein Spieler mehr einbringt, als er kostet | – |

**Gesamt bis inkl. Phase 3: ca. 350–600 $.** Ohne Gamepässe oder Developer Products kommt das
Geld nicht zurück. Dann ist die Werbung eine reine Investition in Spielerzahlen (siehe Offene
Entscheidung 4).

### 15.4 Was eine Anzeige gut macht
- **Icon und Thumbnail entscheiden über den Klick:** bunte Insel, große Zahlen, ein goldener Drop,
  wenig Text, auf dem Handy gut lesbar. Varianten testen und die beste behalten.
- **Die erste Minute muss sitzen.** Wer über Werbung kommt, kennt das Spiel nicht. Erster Kauf in
  unter 20 s, und in den ersten 2 Minuten kommt garantiert ein goldener Drop („Anfängerglück“).
- **Timing:** Werbung zusammen mit einem Update oder Event schalten. Dann ist im Spiel was los, und
  die Roblox-Empfehlungen achten stark darauf, wie lange Spieler bleiben.
- **Ehrlich bleiben:** nur zeigen, was es im Spiel wirklich gibt (siehe Abschnitt 7).

### 15.5 Kostenlose Kanäle (laufen immer parallel)
- **Devlog-Clips:** „Ich baue ein Roblox-Spiel, Tag 1“ auf TikTok / YouTube Shorts.
  Kostet nichts und baut schon vor dem Launch Fans auf.
- **Roblox-Gruppe + Discord** für Update-Ankündigungen und Feedback.
- **Einladungs-System (5.6):** Jeder Spieler wird zum Werber.
- **Kleine Roblox-YouTuber/Streamer** anschreiben und ihnen einen Code für exklusive Deko geben.
  Ein Code-System kommt dafür in den Ideen-Pool.

## 16. ❓ Offene Entscheidungen

1. **Name:** *Sky Island Factory* oder was anderes?
2. **Spieler pro Server:** 6 (Standard) oder 8?
3. **Speichern:** ProfileStore (bewährt, weniger Code) oder selbst gebaut (mehr Kontrolle, mehr Risiko)?
   → Empfehlung: **ProfileStore**
4. **Monetarisierung:** Gamepässe von Anfang an mitplanen oder erst nach dem Launch?
5. **Plattform-Fokus:** Mobile zuerst (größere Buttons, Pads statt Tastatur) oder PC?
6. **Team:** Baust du die Map/Models in Studio selbst, oder brauchen wir Platzhalter-Models aus Code?
7. **Werbebudget:** Passen ca. 350–600 $ bis inkl. Launch-Push, oder willst du mehr bzw. weniger einplanen?
8. **Easter Egg #10** (zu zweit, siehe 5.5): mit aufnehmen?

## 17. Quellen (Stand Dezember 2026)

- Roblox Creator Docs – Friend referral system: https://create.roblox.com/docs/production/promotion/referral-system
- Roblox Creator Docs – Player invite prompts: https://create.roblox.com/docs/production/promotion/invite-prompts
- Roblox DevForum – Sponsored Experiences moving to Ads Manager: https://devforum.roblox.com/t/sponsored-experiences-moving-to-ads-manager/2661756
- Roblox DevForum – Rewards für Einladungen (Community-Diskussion): https://devforum.roblox.com/t/is-rewarding-a-player-in-game-currency-for-inviting-their-friends-allowed/703798
- Kosten pro Play (Drittanbieter): https://clipclip.io/guides/roblox-ads-manager
- Budget-Empfehlungen (Drittanbieter): https://rowatcher.com/news/roblox-ads-in-2026-the-minimum-budget-that-actually-works
- Werbeformen (Drittanbieter): https://metaclip.app/guides/roblox-ad-formats
