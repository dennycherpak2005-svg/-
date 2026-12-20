--!strict
-- leaderstats (die Spielerliste oben rechts). Das globale Leaderboard kommt
-- in Version 1.1 dazu.

local PlayerData = require(script.Parent.PlayerData)
local Wallet = require(script.Parent.Wallet)

local cashValues: { [Player]: IntValue } = {}

local Leaderstats = {}

function Leaderstats.init()
	PlayerData.Loaded:Connect(function(player, data)
		local folder = Instance.new("Folder")
		folder.Name = "leaderstats"

		local cash = Instance.new("IntValue")
		cash.Name = "Cash"
		cash.Value = math.floor(data.cash)
		cash.Parent = folder

		folder.Parent = player
		cashValues[player] = cash
	end)

	PlayerData.Releasing:Connect(function(player)
		cashValues[player] = nil
	end)

	Wallet.CashChanged:Connect(function(player, cash)
		local value = cashValues[player]
		if value then
			value.Value = math.floor(cash)
		end
	end)
end

return Leaderstats
