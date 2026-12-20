--!strict
-- Katalog aller kaufbaren Teile. Die Reihenfolge in RAW ist die Kauf-Reihenfolge:
-- jedes Teil schaltet das nächste frei. Preise kommen aus Formulas.itemPrice.
--
-- Positionen sind relativ zur Inselmitte (Oberkante = y 0, +Z zeigt zum Spawn).
-- Echte Models in ServerStorage.PlotTemplate.Items.<id> ersetzen die Platzhalter.

local Types = require(script.Parent.Parent.Types)
local Economy = require(script.Parent.Economy)
local Formulas = require(script.Parent.Parent.Util.Formulas)

type ItemDef = Types.ItemDef
type ItemKind = Types.ItemKind

type RawItem = {
	id: string,
	name: string,
	kind: ItemKind,
	incomePerSecond: number?,
	dropInterval: number?,
	multiplier: number?,
	position: Vector3,
	size: Vector3,
	rotationY: number?,
	color: Color3,
	padPosition: Vector3,
}

-- Förderband läuft entlang X von -40 bis +40 bei z = -4.
local BELT_Z = -4
local DROPPER_Z = -10 -- Block nördlich vom Band, Düse hängt über dem Band
local PAD_ROW_Z = 10
local DECOR_PAD_ROW_Z = 18

local function dropper(
	id: string,
	name: string,
	x: number,
	income: number,
	interval: number,
	color: Color3
): RawItem
	return {
		id = id,
		name = name,
		kind = "Dropper",
		incomePerSecond = income,
		dropInterval = interval,
		position = Vector3.new(x, 4, DROPPER_Z),
		size = Vector3.new(5, 8, 6),
		color = color,
		padPosition = Vector3.new(x, 0, PAD_ROW_Z),
	}
end

local function refiner(
	id: string,
	name: string,
	x: number,
	multiplier: number,
	color: Color3
): RawItem
	return {
		id = id,
		name = name,
		kind = "Refiner",
		multiplier = multiplier,
		position = Vector3.new(x, 4, BELT_Z),
		size = Vector3.new(4, 8, 10),
		color = color,
		padPosition = Vector3.new(x, 0, PAD_ROW_Z),
	}
end

local RAW: { RawItem } = {
	{
		id = "belt_1",
		name = "Conveyor Belt",
		kind = "Conveyor",
		position = Vector3.new(0, 0.75, BELT_Z),
		size = Vector3.new(80, 1.5, 6),
		color = Color3.fromRGB(60, 62, 70),
		padPosition = Vector3.new(0, 0, PAD_ROW_Z),
	},
	dropper("dropper_stone", "Stone Dropper", -36, 1, 2.0, Color3.fromRGB(140, 140, 140)),
	dropper("dropper_coal", "Coal Dropper", -29, 1.5, 1.8, Color3.fromRGB(45, 45, 50)),
	{
		id = "fence_1",
		name = "Island Fence",
		kind = "Decor",
		position = Vector3.new(0, 2, -44),
		size = Vector3.new(92, 4, 1),
		color = Color3.fromRGB(150, 105, 65),
		padPosition = Vector3.new(-30, 0, DECOR_PAD_ROW_Z),
	},
	dropper("dropper_copper", "Copper Dropper", -22, 2.5, 1.6, Color3.fromRGB(200, 120, 70)),
	refiner("refiner_polisher", "Polisher", 22, 1.25, Color3.fromRGB(90, 190, 200)),
	dropper("dropper_iron", "Iron Dropper", -15, 4, 1.5, Color3.fromRGB(170, 175, 185)),
	{
		id = "tree_1",
		name = "Palm Tree",
		kind = "Decor",
		position = Vector3.new(-34, 6, 30),
		size = Vector3.new(2, 12, 2),
		color = Color3.fromRGB(110, 80, 50),
		padPosition = Vector3.new(-15, 0, DECOR_PAD_ROW_Z),
	},
	dropper("dropper_silver", "Silver Dropper", -8, 6, 1.4, Color3.fromRGB(215, 220, 230)),
	refiner("refiner_smelter", "Smelter", 29, 1.5, Color3.fromRGB(230, 110, 40)),
	dropper("dropper_gold", "Gold Dropper", -1, 9, 1.3, Color3.fromRGB(245, 200, 60)),
	{
		id = "lantern_1",
		name = "Lantern",
		kind = "Decor",
		position = Vector3.new(14, 3, 30),
		size = Vector3.new(1.5, 6, 1.5),
		color = Color3.fromRGB(255, 220, 120),
		padPosition = Vector3.new(15, 0, DECOR_PAD_ROW_Z),
	},
	dropper("dropper_ruby", "Ruby Dropper", 6, 14, 1.2, Color3.fromRGB(210, 40, 70)),
	dropper("dropper_crystal", "Crystal Dropper", 13, 20, 1.0, Color3.fromRGB(150, 110, 255)),
	refiner("refiner_press", "Crystal Press", 36, 1.75, Color3.fromRGB(170, 120, 255)),
	{
		id = "lighthouse_1",
		name = "Lighthouse",
		kind = "Decor",
		position = Vector3.new(38, 10, 36),
		size = Vector3.new(6, 20, 6),
		color = Color3.fromRGB(240, 240, 240),
		padPosition = Vector3.new(30, 0, DECOR_PAD_ROW_Z),
	},
}

local list: { ItemDef } = {}
local byId: { [string]: ItemDef } = {}

for index, raw in RAW do
	local order = index - 1
	assert(byId[raw.id] == nil, `Doppelte Item-Id {raw.id}`)
	local def: ItemDef = {
		id = raw.id,
		name = raw.name,
		kind = raw.kind,
		order = order,
		price = Formulas.itemPrice(Economy.PRICE_BASE, Economy.PRICE_GROWTH, order),
		requires = if order > 0 then RAW[index - 1].id else nil,
		incomePerSecond = raw.incomePerSecond,
		dropInterval = raw.dropInterval,
		multiplier = raw.multiplier,
		position = raw.position,
		size = raw.size,
		rotationY = raw.rotationY or 0,
		color = raw.color,
		padPosition = raw.padPosition,
	}
	table.insert(list, def)
	byId[def.id] = def
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	count = #list,
})
