--!strict
-- Der einzige Ort, an dem sich das Geld eines Spielers ändert.
-- Veröffentlicht den Stand als Player-Attribut "Cash" (für HUD und Effekte)
-- und als Signal (für leaderstats und spätere Systeme).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData = require(script.Parent.PlayerData)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)

type CashReason = Types.CashReason

local Wallet = {}

-- (player, neuer Stand, Änderung, Grund)
Wallet.CashChanged = Signal.new() :: Signal.Signal<Player, number, number, CashReason>

local function isValidAmount(amount: number): boolean
	return amount == amount and amount >= 0 and amount < math.huge
end

local function publish(player: Player, cash: number, delta: number, reason: CashReason)
	player:SetAttribute("Cash", cash)
	Wallet.CashChanged:Fire(player, cash, delta, reason)
end

function Wallet.getCash(player: Player): number
	local data = PlayerData.get(player)
	return if data then data.cash else 0
end

-- Geld gutschreiben. Zählt auch fürs Leaderboard (totalEarned).
function Wallet.add(player: Player, amount: number, reason: CashReason): boolean
	assert(isValidAmount(amount), `Ungültiger Betrag {amount}`)
	local data = PlayerData.get(player)
	if data == nil then
		return false
	end
	data.cash += amount
	data.totalEarned += amount
	publish(player, data.cash, amount, reason)
	return true
end

-- Geld abziehen, nur wenn genug da ist. Gibt zurück, ob es geklappt hat.
function Wallet.trySpend(player: Player, amount: number, reason: CashReason): boolean
	assert(isValidAmount(amount), `Ungültiger Betrag {amount}`)
	local data = PlayerData.get(player)
	if data == nil or data.cash < amount then
		return false
	end
	data.cash -= amount
	publish(player, data.cash, -amount, reason)
	return true
end

function Wallet.init()
	PlayerData.Loaded:Connect(function(player, data)
		publish(player, data.cash, 0, "Load")
	end)
end

return Wallet
