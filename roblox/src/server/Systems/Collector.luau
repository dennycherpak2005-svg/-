--!strict
-- Die Kasse: Drüberlaufen leert sie aufs Konto. Nur der Besitzer kann kassieren.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Shared.Config.Economy)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Production = require(script.Parent.Production)
local Wallet = require(script.Parent.Wallet)

local lastCollect: { [Player]: number } = {}

local Collector = {}

local function collect(player: Player)
	local now = os.clock()
	if now - (lastCollect[player] or 0) < Economy.COLLECT_COOLDOWN then
		return
	end
	lastCollect[player] = now

	local data = PlayerData.get(player)
	if data == nil then
		return
	end
	local amount = math.floor(data.stored)
	if amount < 1 then
		return
	end
	data.stored -= amount
	Wallet.add(player, amount, "Collect")
	Production.publishCollector(player)
	Net.fireClient("Collected", player, amount)
end

function Collector.start()
	-- start statt init: Plots legt die Inseln erst in seinem init an
	for _, record in Plots.all() do
		record.collector.Touched:Connect(function(hit)
			local owner = record.owner
			if owner == nil then
				return
			end
			local character = owner.Character
			if character and hit:IsDescendantOf(character) then
				collect(owner)
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastCollect[player] = nil
	end)
end

return Collector
