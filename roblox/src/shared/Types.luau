--!strict
-- Gemeinsame Typen für Client und Server. Alles, was über die Grenze geht
-- (Profil, Katalog, Remote-Payloads), wird hier definiert.

export type ItemKind = "Conveyor" | "Dropper" | "Refiner" | "Decor"

-- Ein kaufbares Teil der Insel.
export type ItemDef = {
	id: string,
	name: string,
	kind: ItemKind,
	order: number, -- Position in der Kauf-Reihenfolge (0 = erstes Teil)
	price: number,
	requires: string?, -- Dieses Teil muss vorher gekauft sein
	incomePerSecond: number?, -- nur Dropper: Grundwert pro Sekunde
	dropInterval: number?, -- nur Dropper: Sekunden zwischen zwei sichtbaren Drops (Optik)
	multiplier: number?, -- nur Refiner: Multiplikator auf das Einkommen
	-- Platzhalter-Layout relativ zur Inselmitte (Oberkante der Insel = y 0)
	position: Vector3,
	size: Vector3,
	rotationY: number, -- Grad
	color: Color3,
	padPosition: Vector3,
}

-- Gespeichertes Spielerprofil (ProfileStore). Neue Felder bekommen einen
-- Standardwert im Template (Reconcile füllt sie automatisch auf); nur
-- strukturelle Änderungen brauchen eine Migration und ein neues `version`.
export type PlayerData = {
	version: number,
	cash: number,
	totalEarned: number,
	rebirths: number,
	purchased: { [string]: boolean },
	stored: number, -- Geld, das in der Kasse liegt und noch nicht eingesammelt ist
	stats: {
		playTime: number,
		joins: number,
	},
	settings: {
		music: boolean,
		sfx: boolean,
		vibration: boolean,
	},
	lastSeen: number,
}

-- Erstes Paket an den Client nach dem Laden.
export type StateSnapshot = {
	cash: number,
	income: number,
	stored: number,
	plotId: number,
	purchasedCount: number,
	totalItems: number,
}

export type CashReason = "Collect" | "Purchase" | "Bonus" | "Load"

return nil
