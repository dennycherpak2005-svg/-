--!strict
-- Die EINE Liste aller RemoteEvents. Neues Remote = eine Zeile hier.
--
-- Zustand (Cash, Einkommen, Kasse, Insel) läuft über Attribute an Player und
-- Insel-Teilen, nicht über Remotes: Attribute kommen auch dann richtig an, wenn
-- der Client später lädt als der Server feuert. Remotes sind nur für Momente
-- (Effekte, Meldungen) und für Anfragen des Clients.
--
-- Client → Server gibt es in M1/M2 bewusst noch keine: Kaufen und Kassieren
-- laufen über Berührung auf dem Server.

export type RemoteName =
	"Collected" -- Server → Client: amount (Effekt „+$X“, Münzen ins HUD)
	| "Notify" -- Server → Client: text, kind

local NAMES: { RemoteName } = {
	"Collected",
	"Notify",
}

export type NotifyKind = "Info" | "Success" | "Error"

return table.freeze({
	NAMES = table.freeze(NAMES),
})
