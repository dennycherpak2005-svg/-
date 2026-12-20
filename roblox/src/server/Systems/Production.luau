--!strict
-- Einkommen ist abstrakt: Der Server rechnet pro Tick, wie viel Geld in die
-- Kasse fließt. Die fallenden Drops sieht nur der Client (DropVisuals), sie
-- sind reine Optik und können nicht „geklaut“ werden.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Shared.Config.Economy)
local Formulas = require(ReplicatedStorage.Shared.Util.Formulas)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Types = require(ReplicatedStorage.Shared.Types)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Purchases = require(script.Parent.Purchases)

local incomeByPlayer: { [Player]: number } = {}

local Production = {}

-- Rebirth-, Event- und Pass-Multiplikatoren kommen in späteren Meilensteinen dazu.
local function bonusMultiplier(_player: Player, _data: Types.PlayerData): number
	return 1
end

function Production.recompute(player: Player)
	local data = PlayerData.get(player)
	if data == nil then
		return
	end
	local sources: { Formulas.IncomeSource } = {}
	for id in data.purchased do
		local def = Items.byId[id]
		if def then
			table.insert(sources, {
				kind = def.kind,
				incomePerSecond = def.incomePerSecond,
				multiplier = def.multiplier,
			})
		end
	end
	local income = Formulas.incomePerSecond(sources, bonusMultiplier(player, data))
	incomeByPlayer[player] = income
	player:SetAttribute("Income", income)
end

function Production.getIncome(player: Player): number
	return incomeByPlayer[player] or 0
end

-- Kassenstand als Attribut an der Kasse veröffentlichen (für die Anzeige).
function Production.publishCollector(player: Player)
	local data = PlayerData.get(player)
	local record = Plots.get(player)
	if data == nil or record == nil then
		return
	end
	local capacity = Formulas.collectorCapacity(
		Production.getIncome(player),
		Economy.COLLECTOR_CAP_SECONDS,
		Economy.COLLECTOR_MIN_CAPACITY
	)
	record.collector:SetAttribute("Stored", math.floor(data.stored))
	record.collector:SetAttribute("Capacity", math.floor(capacity))
end

local function tick(dt: number)
	for player, income in incomeByPlayer do
		local data = PlayerData.get(player)
		if data and income > 0 then
			local capacity = Formulas.collectorCapacity(
				income,
				Economy.COLLECTOR_CAP_SECONDS,
				Economy.COLLECTOR_MIN_CAPACITY
			)
			data.stored = Formulas.fillCollector(data.stored, income, dt, capacity)
			Production.publishCollector(player)
		end
	end
end

function Production.init()
	Plots.PlotAssigned:Connect(function(player)
		Production.recompute(player)
		Production.publishCollector(player)
	end)
	Purchases.ItemPurchased:Connect(function(player)
		Production.recompute(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		incomeByPlayer[player] = nil
	end)
end

function Production.start()
	-- Ein Loop für alle Spieler, nicht einer pro Dropper
	local last = os.clock()
	while true do
		task.wait(Economy.TICK_SECONDS)
		local now = os.clock()
		tick(now - last)
		last = now
	end
end

return Production
