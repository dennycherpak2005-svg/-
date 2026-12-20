# 🏝️ Roblox-Tycoon – Projektplan

> **Status:** Nur Planung. Noch kein Code, noch kein Studio-Place.
> **Thema:** Schwebende Insel-Fabrik ✅ · **Name:** *Sky Island Factory* ✅ · **6 Spieler/Server** ✅ · **Mobile zuerst** ✅

---

## 1. Pitch

Jeder Spieler bekommt eine eigene **schwebende Insel**. Darauf baut er Schritt für Schritt
eine Fabrik: **Erzeuger** spucken Rohstoffe aus, **Förderbänder** bringen sie zu
**Veredlern**, die den Wert erhöhen, und am Ende landet das Geld in der **Kasse**.
Mit dem Geld kauft man die nächsten Teile, bis die Insel voll ist. Dann folgt der
**Rebirth**: alles zurücksetzen und mit einem dauerhaften Multiplikator neu starten.

Dazu kommen **Überraschungen und Geheimnisse**: goldene Drops, Sternschnuppen-Regen und
versteckte Easter Eggs, die man in einem Sammelbuch abhakt. Auf der **Boss-Wolke** kämpfen alle
zusammen gegen **Mini-Bosse** und holen sich Ausrüstung und Loot.

**Zielgruppe:** Gelegenheitsspieler, **Mobile zuerst** (PC läuft natürlich mit). Kurze Sessions (10–20 min) sollen sich lohnen,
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
- Shop mit Gamepässen, Gratis-Probe und Vorschau auf der eigenen Insel (siehe 16), live zum Launch
- Saison-Events nach Datum (Schnee im Dezember, Kürbisse an Halloween)

### Version 1.3 „Sturmwolken“ (vor dem Soft-Launch)
- Boss-Wolke mit den ersten 2 Mini-Bossen (Rost-Golem, Sturmkrähe) (siehe 7)
- Ausrüstung mit 3 Slots, Werkbank zum Craften und Verschmelzen
- Loot mit Seltenheiten, Glücks-Garantie und Lichtsäulen-Moment
- Weitere Bosse kommen als eigene Updates nach dem Launch. Das erste davon (Lava-Schnecke)
  ist der Anlass für den Werbe-Push.

### Später (Ideen-Pool, nicht festgelegt)
- Kleine Quests
- Code-System für exklusive Deko (z. B. für YouTuber, siehe 17.5)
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
| Loot | jeder Boss-Sieg | Truhe platzt auf, Lichtsäule in Seltenheitsfarbe | 7.5 |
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
- **Geist-Vorschau:** Das nächste Teil steht halb durchsichtig auf der Insel, bevor man es kauft.
  Man sieht also schon, was man gleich bekommt.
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
| **Zu-zweit-Geheimnis** | Zwei Druckplatten auf der Spawn-Insel gleichzeitig betreten (Easter Egg #10) | Badge für beide |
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

> ✅ Alle 10 Ideen sind abgesegnet.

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
| 10 | **Zu zweit** | Zwei Druckplatten auf der Spawn-Insel gleichzeitig betreten, geht nur mit einem zweiten Spieler | Badge für beide |

Dazu kommt im Sammelbuch das **Bestiarium**: eine Seite pro Mini-Boss, die beim ersten Sieg
aufgedeckt wird (siehe 7.4).

Neue Geheimnisse lassen sich mit Updates einfach nachliefern. Das gibt einen Grund, nach jedem
Update wieder reinzuschauen.

## 7. ⚔️ Mini-Bosse, Ausrüstung & Loot

**Idee:** Über den Inseln ziehen Sturmwolken auf. Auf der **Boss-Wolke** in der Mitte der Map
erscheinen regelmäßig Mini-Bosse, die alle Spieler im Server **zusammen** besiegen. Jeder bekommt
seinen **eigenen Loot**: Ausrüstung zum Kämpfen und Materialien, die die eigene Fabrik stärker
machen. Kampf und Tycoon hängen also zusammen, und der Kampf fühlt sich nicht wie ein angeklebtes
zweites Spiel an.

### 7.1 Der Boss-Loop

```
 Fabrik verdient Cash ───────► bessere Ausrüstung craften
        ▲                                 │
        │                                 ▼
 Boss-Material schaltet          Mini-Boss besiegen (zusammen)
 Spezial-Teile für die Insel ◄── Loot: Material + Ausrüstung
```

### 7.2 Die Mini-Bosse

| Stufe | Boss | Freigeschaltet bei | Mechanik (so weicht man aus) | Material |
| --- | --- | --- | --- | --- |
| 1 | **Rost-Golem** | Insel 25 % | Stampft, rote Schockwellen-Ringe laufen über den Boden → drüberspringen | Zahnräder ⚙️ |
| 2 | **Sturmkrähe** | Insel 75 % | Fliegt und wirft Blitzfedern, landet zum Verschnaufen und ist nur dann verwundbar | Sturmfedern 🪶 |
| 3 | **Lava-Schnecke** | 1. Rebirth | Hinterlässt eine Lava-Spur, vorne harter Panzer, Schaden nur von hinten | Lava-Kerne 🔥 |
| 4 | **Kristall-Wächter** | 3 Rebirths | Teilt sich bei 50 % Leben in drei kleine Wächter | Kristalle 💎 |
| 5 | **Wolkenkönig** | 5 Rebirths, nur beim Sternschnuppen-Regen | Mehrere Phasen, ruft Sturmkrähen zu Hilfe | Kronensplitter 👑 |

- **Takt:** Alle ~10 min erscheint ein Boss auf der Boss-Wolke, dazu eine Ansage an den ganzen
  Server („⚡ Der Rost-Golem ist erschienen!“). Hin kommt man per Sprungpad von der Spawn-Insel.
- **Welcher Boss?** Reihum alle Bosse, die mindestens ein Spieler im Server freigeschaltet hat.
  Der Rost-Golem kommt mindestens jedes zweite Mal, damit Neue auch mitmachen können. Wer einen
  Boss noch nicht freigeschaltet hat, sieht „Ab Insel 75 %“ und kann zuschauen.
- **Leben wächst mit der Zahl der Kämpfer.** Allein schaffbar, zu sechst trotzdem spannend.
- **Fair auf dem Handy:** Jeder Angriff wird 1 s vorher angezeigt (rote Fläche am Boden).
  Ausweichen heißt rauslaufen oder springen.
- **K.o. ist harmlos:** kurz umgefallen, nach 5 s wieder am Arena-Rand. Es geht nichts verloren.
- **Kampfdauer:** Ziel 60–120 s.

### 7.3 Ausrüstung

| Slot | Wirkt auf | Beispiele (aufsteigend) |
| --- | --- | --- |
| **Werkzeug** (Waffe) | Schaden und Angriffstempo | Schraubenschlüssel → Hammer → Blitz-Bohrer → Lava-Hammer → Kristall-Klinge |
| **Overall** (Rüstung) | Leben | Arbeiter-Overall → Sturm-Mantel → Lava-Rüstung → Kristall-Panzer |
| **Talisman** | **die Fabrik:** +% Einkommen, schnellere Kasse, mehr goldene Drops | Glücks-Zahnrad, Sturmfeder-Amulett, Lava-Herz, Kristall-Auge |

**Seltenheiten:** Gewöhnlich (grau) · Selten (blau) · Episch (lila) · Legendär (gold) ·
Mythisch (Regenbogen). Höhere Seltenheit heißt bessere Werte und schönerer Look.

**Werkbank** (kaufbares Teil auf der eigenen Insel):
- **Craften:** Material + Cash → ein bestimmtes Teil, ganz ohne Zufall. Es gibt also immer einen
  sicheren Weg zum Ziel.
- **Verschmelzen:** 3 gleiche Teile → 1 Teil eine Seltenheit höher. Doppelte Drops sind nie wertlos.

### 7.4 Loot

- **Jeder bekommt seinen eigenen Loot**, niemand kann einem etwas wegschnappen. Damit AFK-Spieler
  nicht mitkassieren, muss man mindestens 5 % des Schadens gemacht oder 30 s aktiv mitgekämpft haben.
- **Pro Sieg:** Cash (wächst mit dem eigenen Einkommen), 2–5 Boss-Material und in 50 % der Siege
  ein Ausrüstungsteil:

| Seltenheit | Chance, wenn Ausrüstung droppt (Startwert) |
| --- | --- |
| Gewöhnlich | 60 % |
| Selten | 28 % |
| Episch | 9 % |
| Legendär | 2,7 % |
| Mythisch | 0,3 % |

- **Glücks-Garantie:** Spätestens beim 15. Sieg über denselben Boss ohne Episch gibt es garantiert
  Episch, spätestens beim 60. Legendär. Pech hat also eine Obergrenze. Der Zähler steht sichtbar
  im Inventar („Legendär garantiert in 12 Siegen“), das ist gleich das nächste Ziel.
- **Erster Sieg** über jeden Boss: garantiert ein seltenes Teil, ein Badge und ein Eintrag im
  **Bestiarium** (neue Seite im Sammelbuch).
- **Spezial-Teile für die Insel** aus Boss-Material, z. B. der „Lava-Veredler“ (×3 Wert, kostet
  20 Lava-Kerne + Cash). So bringt Kämpfen die Fabrik weiter.

### 7.5 Der Loot-Moment (Juice)
- Die Truhe fällt vom Boss, wackelt und platzt auf.
- Eine **Lichtsäule in der Farbe der Seltenheit** schießt hoch. Man sieht schon von Weitem,
  was jemand bekommen hat.
- Jede Seltenheit hat einen eigenen Sound, Legendär und Mythisch dazu kurze Zeitlupe und Kamerazoom.
- Server-Ansage bei Legendär und Mythisch („🌈 … hat die Kristall-Klinge gefunden!“).
- Im Kampf: Schadenszahlen fliegen hoch, der Boss blinkt bei Treffern weiß, bei kritischen Treffern
  wackelt kurz die Kamera, oben läuft der Boss-Lebensbalken.

### 7.6 Regeln
- Ausrüstung und Boss-Loot sind **nur erspielbar**, nie mit Robux, auch nicht als „Glücks-Boost“.
  Nur so fühlt sich ein erkämpftes Teil wirklich wertvoll an.
- Alle Chancen stehen in der Config und sind im Spiel über einen Info-Button an der Truhe einsehbar.

## 8. ⚖️ Fair bleiben (bewusste Grenzen)

Das Ziel: Die Leute **kommen gern wieder**, weil es Spaß macht, und nicht, weil sie nicht aufhören
können. Das hat auch einen praktischen Grund. Ein großer Teil der Roblox-Spieler ist minderjährig,
Roblox hat strenge Regeln zur Monetarisierung, und Eltern wie Spieler merken Abzocke schnell.
Das gibt schlechte Bewertungen und die Spieler sind weg.

Deshalb nicht im Spiel:
- **Keine bezahlten Zufallsboxen** (Lootboxen). Alles mit Zufall aus 5.3 und 7.4 ist kostenlos.
- **Keine Strafen fürs Nicht-Einloggen.** Kein Streak, der verfällt, keine „deine Fabrik geht kaputt“-Mechanik.
- **Kein Zeitdruck bei Käufen mit Robux.** Kein „nur noch 5 Minuten!“, keine Fake-Knappheit.
- **Pausen werden belohnt:** Offline-Einnahmen machen das Wiederkommen schön, statt Dauer-Grinden
  zu erzwingen.
- **Loot nur erspielen:** Ausrüstung und Boss-Loot gibt es nie für Robux (siehe 7.6).
- **Proben ohne Druck:** Gratis-Proben und Angebote folgen festen Regeln (siehe 16.4).
- **Einladen ohne Druck:** Nur ein Button, kein „Lade 3 Freunde ein, sonst geht's nicht weiter“.
  Wer allein spielt, kommt genauso durch, nur ohne die Extras.
- **Ehrliche Werbung:** Icon, Thumbnails und Ads zeigen das echte Spiel. Nie „Gratis Robux“ oder
  Dinge, die es im Spiel nicht gibt (siehe Abschnitt 17).

## 9. Technische Kernentscheidungen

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
8. **Spielstände mit ProfileStore** (Library von loleris). Session-Lock, Autosave und Schutz gegen
   Duplizieren sind eingebaut. `PlayerData.luau` ist nur eine dünne Schicht darüber, damit der Rest
   des Codes die Library nicht direkt kennt.
9. **Platzhalter aus Code.** Bis echte Models fertig sind, erzeugt `Placeholders.luau` beim Start
   einfache Klötze für jede Insel, jedes `ItemId` und jeden Boss (Farbe nach Art: Erzeuger, Band, Veredler,
   Deko). Ein echtes Model muss später nur **gleich heißen** und ersetzt den Platzhalter, ohne dass
   sich am Code etwas ändert.
10. **Mobile zuerst.** Buttons mindestens 48 × 48 px, UI mit Scale statt festen Pixeln, alles per
    Touch bedienbar (Pads zum Drauflaufen statt Tasten), Effekte und Fake-Drops mit Obergrenze.
    Getestet wird mit dem Handy-Emulator in Studio und auf einem echten Handy.
11. **Kampf server-autoritativ.** Der Client schickt nur „ich greife an“. Cooldown, Reichweite,
    Treffer und Schaden prüft und rechnet der Server. Bosse gehören dem Server
    (`SetNetworkOwner(nil)`), Treffer werden per räumlicher Abfrage (`GetPartBoundsInRadius`)
    gesucht statt mit `Touched`. Loot, Item-IDs und Glücks-Zähler erzeugt nur der Server.

## 10. Das Gerüst (Ordnerstruktur, Rojo)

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
│   │   ├── Social.luau       Freundes-Bonus, Server-Ziele, Einladungs-Belohnungen und -Limits
│   │   ├── Store.luau        Gamepass-/Produkt-IDs, Probezeiten, Angebots-Auslöser, Skins
│   │   ├── Bosses.luau       Leben, Angriffe, Freischaltung, Spawn-Takt
│   │   ├── Gear.luau         Ausrüstung, Seltenheiten, Werte, Werkbank-Rezepte
│   │   └── Loot.luau         Loot-Tabellen, Chancen, Glücks-Garantie
    │   └── Util/
    │       ├── Formulas.luau     Preis-, Einkommen- und Rebirth-Formeln (pure, testbar)
    │       ├── Format.luau       1.2K / 3.4M / 5.6B Zahlenformat
│       └── Combat.luau       Schadens- und Lebensformeln (pure, testbar)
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
│       ├── Store.luau        Gamepass-Besitz, ProcessReceipt, Skins wirklich setzen
│       ├── Trials.luau       Gratis-Proben starten/beenden, „extra verdient“ mitzählen
│       ├── Offers.luau       passendes Angebot zum richtigen Moment, Limits aus 16.4
    │       ├── Leaderstats.luau  leaderstats + globales Leaderboard
│       ├── Bosses.luau       Spawn-Takt, Boss-KI als Zustandsautomat, Angriffe mit Vorwarnung, Schaden pro Spieler zählen
│       ├── Combat.luau       Angriffe prüfen, Treffer berechnen, Spieler-Leben und K.o.
│       ├── Loot.luau         Loot würfeln, Glücks-Garantie, erster Sieg, persönliche Truhen
│       ├── Gear.luau         Inventar, ausrüsten, craften, verschmelzen
│       ├── Placeholders.luau Klötze für Inseln und Teile erzeugen, solange es keine echten Models gibt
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
            ├── Shop.luau         Shop-Fenster, Kauf-Prompts
            ├── Preview.luau      Skin lokal auf der eigenen Insel anprobieren + Kamerafahrt
            ├── OfferPopup.luau   Probe-Anzeige im HUD, Angebot nach der Probe
            ├── CombatInput.luau  großer Angriffs-Button fürs Handy, Ausweichen
            ├── BossFX.luau       Vorwarnungen am Boden, Boss-Lebensbalken, Schadenszahlen
            ├── LootReveal.luau   Truhe, Lichtsäule, Zeitlupe bei Legendär
            ├── Inventory.luau    Ausrüstung, Werkbank, Glücks-Zähler
            ├── RebirthUI.luau    Bestätigungsdialog
            └── Notify.luau       Toasts und Server-Ansagen
```

> Hinweis: Der CI-Workflow muss unter `.github/workflows/` im **Repo-Root** liegen, nicht in
> `roblox/`, sonst führt GitHub ihn nicht aus.

### Studio-seitige Struktur

Am Anfang erzeugt `Placeholders.luau` alles hier aus Code. Echte Models in Studio ersetzen die
Platzhalter nach und nach, sie müssen nur am gleichen Ort liegen und gleich heißen.

```text
Workspace/
├── Plots/
│   └── Plot1 … Plot6          leere Insel + Attribute: PlotId, OwnerUserId
├── BossArena/                 Boss-Wolke: Spawnpunkt, Arena-Rand zum Wiedereinsteigen, Sprungpad
└── Secrets/                   Ente, verlorene Insel, roter Knopf, Statuen …
                               (Attribut SecretId, Logik steckt in Secrets.luau)
ServerStorage/
└── PlotTemplate/
    ├── Items/<ItemId>         ein Model pro kaufbarem Teil (+ zugehöriges Pad)
    └── Milestones/            Deko für 25 / 50 / 75 / 100 %
ReplicatedStorage/
└── Assets/                    Drop-Meshes, Sounds, Partikel, Konfetti (Client braucht sie)
```

## 11. Datenmodell (Profil v1)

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
  store:        { skin: SkinId?, trialsUsed: { [PassId]: true },
                  activeTrial: { passId, endsAt, extraEarned }?,
                  offersShown: { [OfferId]: true }, receipts: { [PurchaseId]: true } }
  stats:        { playTime, joins, goldenDrops, buttonPresses }
  settings:     { music, sfx, vibration }
  gear:         { items: { [ItemUid]: { id, rarity } },   ← max. 100 Teile
                  equipped: { tool, suit, charm },
                  materials: { gears, feathers, lavaCores, crystals, crownShards },
                  pity: { [BossId]: { epic: number, legendary: number } },
                  bossKills: { [BossId]: number } }
  lastSeen:     number (os.time)   ← für Offline-Einnahmen
}
```

- **Speichern:** Session-Lock (kein Doppel-Join-Dupe), Autosave alle 120 s, Speichern beim
  Verlassen und in `BindToClose`, Retries mit Backoff.
- **Umsetzung:** über ProfileStore (siehe Abschnitt 9, Punkt 8). Session-Lock und Autosave
  übernimmt die Library, BindToClose und das Schema-Versioning bauen wir drumherum.

## 12. Remotes (komplette Liste)

| Name | Richtung | Payload | Server-Check |
| --- | --- | --- | --- |
| `StateSnapshot` | Server → Client | cash, income/s, rebirths, purchased, discovered | – |
| `CashChanged` | Server → Client | neuer Wert, Grund (kassiert / Kauf / Bonus) | – |
| `LuckyDrop` | Server → Client | Art (golden/Regenbogen), Erzeuger-Id | – |
| `WorldEvent` | Server → Client | Event-Typ, Start/Ende | – |
| `Discovery` | Server → Client | SecretId | – |
| `Notify` | Server → Client | Text, Typ | – |
| `ReferralReward` | Server → Client | Art (Startpaket / Freund gebracht / Stufe), Freundesname | – |
| `TrialState` | Server → Client | passId, endsAt, extraEarned | – |
| `Offer` | Server → Client | offerId, passId/productId, Zahl für den Text | – |
| `BossState` | Server → Client | bossId, Leben, Phase, angekündigte Angriffe (Ort, Zeitpunkt) | – |
| `HitFeedback` | Server → Client | Schaden, kritisch?, Ort (gebündelt pro Tick) | – |
| `LootDrop` | Server → Client | Teile, Material, Seltenheit | – |
| `Attack` | Client → Server | (nichts) | Rate-Limit, Werkzeug-Cooldown, Spieler lebt und ist in der Arena, Boss in Reichweite |
| `EquipItem` | Client → Server | itemUid | gehört dem Spieler, passender Slot |
| `CraftItem` | Client → Server | recipeId | gültiges Rezept, genug Material und Cash, Inventar nicht voll |
| `MergeItems` | Client → Server | 3 itemUids | gehören dem Spieler, gleiches Teil, nicht ausgerüstet |
| `RequestTrial` | Client → Server | passId | Rate-Limit, gültige Id, nicht besessen, Probe noch nicht genutzt, ≥ 10 min gespielt |
| `RequestRebirth` | Client → Server | (nichts) | Rate-Limit, genug Cash, Insel voll? |
| `ClaimDaily` | Client → Server | (nichts) | Rate-Limit, heute schon abgeholt? |
| `LikePlot` | Client → Server | PlotId | Rate-Limit, nicht die eigene Insel, 1× pro Insel und Tag |

Käufe, Kassieren, Sterne, Kisten und Geheimnisse brauchen **kein** Remote, das läuft über
Touch/Klick auf dem Server. Das Einladungsfenster öffnet der Client direkt bei Roblox, die
Belohnung entscheidet trotzdem nur der Server beim Join des Freundes.

## 13. Sicherheit & Performance (Checkliste)

- [ ] Kein Client-Wert wird als Wahrheit übernommen (Preise, Beträge, ItemIds nur gegen Config prüfen)
- [ ] Jeder Remote-Handler geht durch Rate-Limit + Typ-Validierung in `Net.luau`
- [ ] Touch-/Klick-Handler prüfen: gehört die Insel diesem Spieler? Steht er nah genug dran? Debounce
- [ ] Zufall nur auf dem Server würfeln (`Random.new()` serverseitig)
- [ ] Badges nur vom Server vergeben, nachdem das Geheimnis serverseitig erkannt wurde
- [ ] `ProcessReceipt` idempotent (PurchaseId merken), erst speichern, dann `PurchaseGranted`
- [ ] Gamepass-Besitz und Skins nur serverseitig, die Vorschau ändert nichts auf dem Server
- [ ] `Attack`: Der Client sagt nie, wen er trifft oder wie viel Schaden er macht
- [ ] Loot, Item-IDs (`HttpService:GenerateGUID`) und Glücks-Zähler nur auf dem Server
- [ ] Craften und Verschmelzen in einem Schritt im Profil (alte Teile raus, neues rein), damit nichts dupliziert wird
- [ ] Inventar-Obergrenze (100 Teile), damit das Profil nicht unbegrenzt wächst
- [ ] Max. 1 Boss gleichzeitig, Projektile mit Obergrenze, Vorwarnungen nur auf dem Client gezeichnet
- [ ] Einladungs-Belohnung nur nach Server-Prüfung: neu im Spiel, 5 min gespielt, nicht selbst eingeladen, Tageslimit
- [ ] `DevCheats` nur mit `RunService:IsStudio()` aktiv
- [ ] StreamingEnabled an; fremde Inseln dürfen beim Client entladen werden
- [ ] Alle Connections werden beim Verlassen und Rebirth sauber getrennt (keine Leaks)
- [ ] Production-Tick: ein Loop für alle Spieler, nicht ein Loop pro Erzeuger
- [ ] Partikel und Fake-Drops haben ein Limit pro Client (Handys!)

## 14. Tooling & Tests

- **Rojo** (Code-Sync), **Wally** (Pakete), **Selene** (Lint), **StyLua** (Format)
- **GitHub Actions:** Lint + Format-Check bei jedem Push
- **Unit-Tests (TestEZ)** für alles in `shared/Util/` (Formeln sind pure Funktionen)
- **Playtests** in Studio mit 2–3 lokalen Clients (Insel-Zuweisung, Speichern, Rebirth, Events)
- **Gefühls-Test:** Leute spielen lassen, ohne etwas zu erklären, und zuschauen, wann sie lächeln
  und wann sie sich langweilen. Daraus wird der Kauf-Takt nachjustiert.

## 15. Meilensteine

| # | Ziel | Fertig, wenn … |
| --- | --- | --- |
| **M0** | Setup | Rojo verbindet, CI läuft, leerer Bootstrap startet ohne Fehler |
| **M1** | Spielbarer Loop + Basis-Juice | 1 Platzhalter-Insel, 5 Teile, Geld fließt, Kasse funktioniert, Kaufen fühlt sich gut an |
| **M2** | Speichern | Rejoin stellt Geld und Insel exakt wieder her |
| **M3** | Multiplayer + Content | 6 Inseln, ~30 Teile, Meilenstein-Deko, keine Konflikte zwischen Spielern |
| **M4** | Rebirth + Balancing | erster Durchlauf ~45–60 min, Rebirth fühlt sich lohnend an |
| **M5** | Überraschungen | goldene Drops, Sternschnuppen, Himmelskisten, Offline-Einnahmen, Tageskalender |
| **M6** | Geheimnisse + Zusammen spielen | Sammelbuch, die ersten 5 Easter Eggs mit Badges, Freundes-Bonus, Server-Ziele, Likes |
| **M7** | Mini-Bosse „Sturmwolken“ | Boss-Wolke, Rost-Golem + Sturmkrähe, Ausrüstung, Werkbank, Loot-Moment, Kampf auf dem Handy getestet |
| **M8** | Soft-Launch | Shop mit Probe und Vorschau live, Mini-Bosse drin, veröffentlicht, Einladungs-System live getestet (geht erst ab 1 Tag live), Kennzahlen aus Abschnitt 17 werden gemessen |
| **M9** | Werbung | Retention-Ziele erreicht, Testkampagne, dann Launch-Push **zusammen mit dem Boss-Update „Lava-Schnecke“** (Abschnitt 17) |
| **M10+** | Boss-Updates | je ein neuer Boss pro Update: Lava-Schnecke (zum Push), dann Kristall-Wächter, Wolkenkönig |

Reihenfolge ist bewusst: **erst Loop, dann Speichern, dann Content, dann Überraschungen.**
Basis-Juice kommt aber schon in M1, weil man ohne ihn nicht beurteilen kann, ob der Loop Spaß macht.
Die Mini-Bosse kommen vor dem Soft-Launch, damit die gemessenen Kennzahlen schon das ganze Spiel
zeigen. Das macht den Weg bis zum Launch spürbar länger, weil Boss-KI, Kampf und Inventar der
größte Brocken im Plan sind.

## 16. 💎 Monetarisierung: Ausprobieren statt Anpreisen

**Idee:** Wie beim Website-Kunden, dem man zeigt, wie *seine eigene* Seite in schön aussehen
könnte. Wir erzählen nicht, wie toll ein Gamepass ist, sondern lassen den Spieler ihn **auf seiner
eigenen Insel erleben**. Wer etwas schon einmal hatte und gesehen hat, was es ihm bringt, kauft
es viel eher.

### 16.1 Warum das wirkt

| Effekt | Was er bedeutet | So nutzen wir ihn |
| --- | --- | --- |
| **Besitztumseffekt** | Was man schon mal hatte, ist einem mehr wert | Gratis-Probe |
| **Eigene Zahlen statt Werbesprüche** | „Du hast 48.2K extra verdient“ wirkt stärker als „2× Cash ist super“ | Probe-Zähler |
| **Sich selbst damit sehen** | Man stellt sich das Ding nicht nur vor, man sieht es bei sich | Vorschau auf der eigenen Insel |
| **Soziales Vorbild** | Was andere Cooles haben, will man auch | Skins sind für alle sichtbar, „Bei mir anprobieren“ |
| **Der richtige Moment** | Ein Angebot, das genau jetzt ein Problem löst | Angebote nach Verhalten |

### 16.2 Die vier Mechaniken

**1. Gratis-Probe (10 min)** für Pässe mit Effekt (2× Cash, Auto-Kasse)
- Einmal pro Pass und Account, frühestens nach 10 min Spielzeit angeboten.
- Während der Probe zeigt das HUD: „×2 Probe · noch 7:32 · extra verdient: **+48.2K**“.
- Am Ende ein ruhiges Popup: „In 10 Minuten hast du mit 2× Cash **48.2K extra** verdient.
  Willst du das dauerhaft?“ **[Kaufen]** **[Nein danke]**

**2. Vorschau auf der eigenen Insel** für Insel-Skins
- Im Shop hat jeder Skin einen Button **„Bei mir anprobieren“**.
- Die eigene Insel wechselt lokal in den Skin, nur der Spieler selbst sieht das. Die Kamera fliegt
  einmal um die Insel, oben steht deutlich „Vorschau“.
- Schließen → alles ist wie vorher. Kaufen → der Server setzt den Skin wirklich.

**3. Bei anderen sehen, bei sich anprobieren**
- Besucht man eine Insel mit Skin, erscheint dort ein kleiner Button „Bei mir anprobieren“.
  Der springt direkt in die Vorschau aus Mechanik 2.

**4. Zeigen, was dem Spieler gefällt**
Das Spiel achtet darauf, wie jemand spielt, und bietet das Passende an:

| Verhalten | Angebot |
| --- | --- |
| 50× zur Kasse gelaufen | „Auto-Kasse macht das für dich. 10 min gratis testen?“ |
| viele Inseln besucht oder geliked | Skin-Vorschau |
| lange Sessions, schon Rebirths gemacht | 2× Cash, Gratis-Probe |
| beim Sternschnuppen-Regen viele Sterne gesammelt | „Sternschnuppen-Regen für alle starten“ (Developer Product) |

Jedes Angebot kommt höchstens **einmal** als Popup, danach steht es nur noch im Shop.

### 16.3 Shop-Inhalt (Vorschlag, Preise werden getestet)

| Art | Produkt | Ausprobieren |
| --- | --- | --- |
| Gamepass | **2× Cash** | 10 min Gratis-Probe |
| Gamepass | **Auto-Kasse** | 10 min Gratis-Probe |
| Gamepass | **Insel-Skins:** Kristall, Lava, Candy, Neon | Vorschau auf der eigenen Insel |
| Developer Product | **Sternschnuppen-Regen für den ganzen Server** | – alle profitieren, der Käufer bekommt eine Server-Ansage „Danke an …!“ |
| Developer Product | **Cash-Paket** (skaliert mit dem eigenen Einkommen) | – |

### 16.4 Regeln für Proben und Angebote
- Die Probe ist klar als Probe markiert, das Ende steht von Anfang an fest.
- Geld, das während der Probe verdient wurde, **bleibt**. Es wird nichts weggenommen.
- Nach der Probe kommt **ein** Angebot **ohne Countdown**, und „Nein danke“ ist genauso groß wie „Kaufen“.
- Wir sagen „Du hast 48.2K extra verdient“, nicht „Gleich verlierst du alles!“. Das Erste macht
  Lust, das Zweite macht Druck.
- In den ersten 10 Minuten kommt kein Angebot. Erst Spaß, dann Shop.
- Höchstens ein Angebots-Popup alle 20 Minuten.
- Die Vorschau ist reine Optik und deutlich als Vorschau markiert.

### 16.5 Technik
- **Gamepass-Besitz** prüft nur der Server (`MarketplaceService:UserOwnsGamePassAsync` beim Join,
  `PromptGamePassPurchaseFinished` nach dem Kauf).
- **Developer Products** laufen über `ProcessReceipt`: Die PurchaseId wird im Profil gemerkt,
  damit nichts doppelt vergeben wird. Erst speichern, dann `PurchaseGranted` zurückgeben.
- **Probe** läuft auf dem Server (Start, Ende). Wie viel sie extra gebracht hat, zählt
  `Production.luau` mit.
- **Vorschau** läuft nur auf dem Client: Skin-Teile lokal klonen, beim Schließen wieder entfernen.
  Andere Spieler sehen davon nichts.

## 17. 📣 Werbung & Wachstum

**Grundregel:** Werbung bringt Leute ins Spiel, ob sie bleiben, entscheidet das Spiel. Deshalb
erst messen, ob es Spaß macht, und dann Geld ausgeben. Werbung für ein Spiel, das die Leute
nach 2 Minuten wieder verlassen, ist verbranntes Geld.

### 17.1 Kennzahlen, bevor Geld fließt
Diese Werte zeigt das Creator Dashboard (Analytics). Die Ziele sind Faustregeln aus der
Community, keine offiziellen Roblox-Werte.

| Kennzahl | Bedeutung | Ziel vor der ersten Kampagne |
| --- | --- | --- |
| D1-Retention | Anteil der Spieler, die am nächsten Tag wiederkommen | ≥ 20 % |
| D7-Retention | Anteil, der nach 7 Tagen noch spielt | ≥ 5 % |
| Ø Session-Länge | wie lange ein Besuch dauert | ≥ 10 min |
| Erster Kauf | Anteil, der in der ersten Minute etwas kauft | ≥ 90 % |

### 17.2 Werbeformen bei Roblox (Ads Manager)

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

### 17.3 Budget-Plan in Phasen

| Phase | Wann | Budget | Was passiert | Weiter, wenn … |
| --- | --- | --- | --- | --- |
| **0 Vorbereitung** | vor Launch | 0 € | Icon, 3–5 Thumbnails, kurzer Trailer, Beschreibung, Roblox-Gruppe, Discord | alles fertig |
| **1 Soft-Launch** | Woche 1–2 | 0 € | Freunde, Gruppe, Devlog-Clips auf TikTok / YouTube Shorts, Einladungs-System läuft | Kennzahlen aus 17.1 erreicht |
| **2 Testkampagne** | ca. Woche 3 | 50–100 $ | Sponsored Experiences, 10–20 $/Tag für 3–5 Tage, 2–3 Icon-Varianten gegeneinander | Klickrate ok **und** Werbe-Spieler bleiben ähnlich lange wie die anderen |
| **3 Launch-Push** | zusammen mit dem ersten Boss-Update (Lava-Schnecke) | 300–500 $ | 1–2 Wochen Sponsored + Search Ads | Einnahmen pro Spieler ≥ Kosten pro Spieler |
| **4 Skalieren** | nur wenn es sich rechnet | flexibel | Budget erhöhen, solange ein Spieler mehr einbringt, als er kostet | – |

**Gesamt bis inkl. Phase 3: ca. 350–600 $.** Ohne Gamepässe oder Developer Products kommt das
Geld nicht zurück. Deshalb kommen die Gamepässe aus Abschnitt 16 schon zum Launch.

### 17.4 Was eine Anzeige gut macht
- **Icon und Thumbnail entscheiden über den Klick:** bunte Insel, große Zahlen, ein goldener Drop,
  wenig Text, auf dem Handy gut lesbar. Varianten testen und die beste behalten.
- **Die erste Minute muss sitzen.** Wer über Werbung kommt, kennt das Spiel nicht. Erster Kauf in
  unter 20 s, und in den ersten 2 Minuten kommt garantiert ein goldener Drop („Anfängerglück“).
- **Timing:** Werbung zusammen mit einem Update oder Event schalten. Dann ist im Spiel was los, und
  die Roblox-Empfehlungen achten stark darauf, wie lange Spieler bleiben.
- **Ehrlich bleiben:** nur zeigen, was es im Spiel wirklich gibt (siehe Abschnitt 8).

### 17.5 Kostenlose Kanäle (laufen immer parallel)
- **Devlog-Clips:** „Ich baue ein Roblox-Spiel, Tag 1“ auf TikTok / YouTube Shorts.
  Kostet nichts und baut schon vor dem Launch Fans auf.
- **Roblox-Gruppe + Discord** für Update-Ankündigungen und Feedback.
- **Einladungs-System (5.6):** Jeder Spieler wird zum Werber.
- **Kleine Roblox-YouTuber/Streamer** anschreiben und ihnen einen Code für exklusive Deko geben.
  Ein Code-System kommt dafür in den Ideen-Pool.

## 18. ✅ Entscheidungen

| # | Frage | Entscheidung |
| --- | --- | --- |
| 1 | Thema | Schwebende Insel-Fabrik |
| 2 | Name | **Sky Island Factory**. Per Websuche kein Spiel mit genau diesem Namen gefunden, es gibt aber ähnliche Insel-/Fabrik-Spiele. Vor dem Veröffentlichen noch einmal direkt in der Roblox-Suche prüfen |
| 3 | Spieler pro Server | **6** |
| 4 | Speichern | **ProfileStore** |
| 5 | Plattform | **Mobile zuerst** |
| 6 | Models | **Erst Platzhalter aus Code**, echte Models ersetzen sie später (siehe Abschnitt 9, Punkt 9) |
| 7 | Easter Eggs | alle **10** aus Abschnitt 6 |
| 8 | Monetarisierung | Gamepässe zum Launch, mit Gratis-Probe und Vorschau (Abschnitt 16) |
| 9 | Shop | wie in 16.3, Skins: **Kristall, Lava, Candy, Neon** |
| 10 | Werbebudget | ca. **350–600 $** bis inkl. Launch-Push (Abschnitt 17) |
| 11 | Mini-Bosse | **5 Bosse, Ausrüstung, Loot** (Abschnitt 7). Zeitpunkt: **vor dem Soft-Launch** mit den ersten 2 Bossen, die anderen 3 als Updates danach |

Damit ist nichts mehr offen. Nächster Schritt wäre **M0 (Setup)**, sobald gebaut werden soll.

## 19. Quellen (Stand Dezember 2026)

- Roblox Creator Docs – Friend referral system: https://create.roblox.com/docs/production/promotion/referral-system
- Roblox Creator Docs – Player invite prompts: https://create.roblox.com/docs/production/promotion/invite-prompts
- Roblox DevForum – Sponsored Experiences moving to Ads Manager: https://devforum.roblox.com/t/sponsored-experiences-moving-to-ads-manager/2661756
- Roblox DevForum – Rewards für Einladungen (Community-Diskussion): https://devforum.roblox.com/t/is-rewarding-a-player-in-game-currency-for-inviting-their-friends-allowed/703798
- Kosten pro Play (Drittanbieter): https://clipclip.io/guides/roblox-ads-manager
- Budget-Empfehlungen (Drittanbieter): https://rowatcher.com/news/roblox-ads-in-2026-the-minimum-budget-that-actually-works
- Werbeformen (Drittanbieter): https://metaclip.app/guides/roblox-ad-formats
