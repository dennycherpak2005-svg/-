--!strict
-- Reine Spielformeln ohne Roblox-Abhängigkeiten. Laufen auf Server und Client
-- (Client nur für Anzeige/Vorschau, der Server ist maßgeblich) und sind in
-- tests/ ohne Roblox testbar.

local Formulas = {}

-- Preis eines Teils an Position `order` der Kauf-Reihenfolge.
function Formulas.itemPrice(base: number, growth: number, order: number): number
	assert(base > 0, "base muss > 0 sein")
	assert(growth >= 1, "growth muss >= 1 sein")
	assert(order >= 0, "order muss >= 0 sein")
	return math.round(base * growth ^ order)
end

export type IncomeSource = {
	kind: string,
	incomePerSecond: number?,
	multiplier: number?,
}

-- Einkommen pro Sekunde: Summe aller Erzeuger × Produkt aller Veredler × Bonus.
function Formulas.incomePerSecond(sources: { IncomeSource }, bonusMultiplier: number): number
	local base = 0
	local multiplier = 1
	for _, source in sources do
		if source.kind == "Dropper" then
			base += source.incomePerSecond or 0
		elseif source.kind == "Refiner" then
			multiplier *= source.multiplier or 1
		end
	end
	return base * multiplier * bonusMultiplier
end

-- Wie viel in die Kasse passt (Einkommen × Sekunden), mindestens `minimum`.
function Formulas.collectorCapacity(income: number, capSeconds: number, minimum: number): number
	return math.max(minimum, income * capSeconds)
end

-- Neuer Kassenstand nach `dt` Sekunden Produktion, gedeckelt auf `capacity`.
function Formulas.fillCollector(
	stored: number,
	income: number,
	dt: number,
	capacity: number
): number
	if stored >= capacity then
		return stored
	end
	return math.min(capacity, stored + income * dt)
end

-- Anteil 0..1 auf dem Weg zum nächsten Kauf.
function Formulas.progress(cash: number, price: number): number
	if price <= 0 then
		return 1
	end
	return math.clamp(cash / price, 0, 1)
end

return table.freeze(Formulas)
