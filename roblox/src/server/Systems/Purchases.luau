--!strict
-- Kauf-Pads: Der Server wertet die Berührung direkt aus, es gibt kein Remote.
-- Prüfungen: Besitzer der Insel, Debounce, schon gekauft?, Vorgänger gekauft?,
-- genug Geld? Preise kommen nur aus der Config, nie vom Client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Shared.Config.Economy)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Wallet = require(script.Parent.Wallet)

type ItemDef = Types.ItemDef
type PlotRecord = Plots.PlotRecord

local PAD_SIZE = Vector3.new(6, 0.6, 6)
local NOT_ENOUGH_COOLDOWN = 2

local Purchases = {}

-- (player, def) nach einem erfolgreichen Kauf
Purchases.ItemPurchased = Signal.new() :: Signal.Signal<Player, ItemDef>

local lastTouch: { [Player]: { [string]: number } } = {}
local lastNotEnough: { [Player]: number } = {}

local function playerFromHit(hit: BasePart): Player?
	local character = hit:FindFirstAncestorOfClass("Model")
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

local function isUnlocked(data: Types.PlayerData, def: ItemDef): boolean
	if data.purchased[def.id] then
		return false
	end
	return def.requires == nil or data.purchased[def.requires] == true
end

local refreshPads: (player: Player, record: PlotRecord) -> ()

local function tryBuy(player: Player, record: PlotRecord, def: ItemDef)
	if record.owner ~= player then
		return
	end
	local data = PlayerData.get(player)
	if data == nil or not isUnlocked(data, def) then
		return
	end

	if not Wallet.trySpend(player, def.price, "Purchase") then
		local now = os.clock()
		if now - (lastNotEnough[player] or 0) > NOT_ENOUGH_COOLDOWN then
			lastNotEnough[player] = now
			local missing = def.price - data.cash
			Net.fireClient("Notify", player, `You need {Format.cash(missing)} more`, "Error")
		end
		return
	end

	data.purchased[def.id] = true
	local pad = record.pads:FindFirstChild(def.id)
	if pad then
		pad:Destroy()
	end
	Plots.placeItem(record, def, true)
	refreshPads(player, record)
	Purchases.ItemPurchased:Fire(player, def)
end

local function createPad(record: PlotRecord, def: ItemDef)
	local pad = Instance.new("Part")
	pad.Name = def.id
	pad.Size = PAD_SIZE
	pad.CFrame = Plots.toWorld(record, def.padPosition + Vector3.new(0, PAD_SIZE.Y / 2, 0))
	pad.Anchored = true
	pad.CanCollide = false
	pad.Material = Enum.Material.Neon
	pad.Color = Color3.fromRGB(80, 220, 120)
	pad.TopSurface = Enum.SurfaceType.Smooth
	pad:SetAttribute("ItemId", def.id)
	pad:SetAttribute("Price", def.price)

	local gui = Instance.new("BillboardGui")
	gui.Name = "Info"
	gui.Size = UDim2.fromScale(8, 3)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.MaxDistance = 120
	gui.AlwaysOnTop = false
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "ItemName"
	nameLabel.Size = UDim2.fromScale(1, 0.5)
	nameLabel.BackgroundTransparency = 1
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.TextStrokeTransparency = 0.2
	nameLabel.Text = def.name
	nameLabel.Parent = gui
	local priceLabel = nameLabel:Clone()
	priceLabel.Name = "Price"
	priceLabel.Position = UDim2.fromScale(0, 0.5)
	priceLabel.TextColor3 = Color3.fromRGB(255, 225, 90)
	priceLabel.Text = Format.cash(def.price)
	priceLabel.Parent = gui
	gui.Parent = pad

	pad.Touched:Connect(function(hit)
		local player = playerFromHit(hit)
		if player == nil or player ~= record.owner then
			return
		end
		local now = os.clock()
		local touches = lastTouch[player]
		if touches == nil then
			touches = {}
			lastTouch[player] = touches
		end
		if now - (touches[def.id] or 0) < Economy.PURCHASE_DEBOUNCE then
			return
		end
		touches[def.id] = now
		tryBuy(player, record, def)
	end)

	pad.Parent = record.pads
end

-- Fehlende Pads für alle freigeschalteten, noch nicht gekauften Teile anlegen.
function refreshPads(player: Player, record: PlotRecord)
	local data = PlayerData.get(player)
	if data == nil then
		return
	end
	for _, def in Items.list do
		if isUnlocked(data, def) and record.pads:FindFirstChild(def.id) == nil then
			createPad(record, def)
		end
	end
end

function Purchases.init()
	Plots.PlotAssigned:Connect(refreshPads)
	Players.PlayerRemoving:Connect(function(player)
		lastTouch[player] = nil
		lastNotEnough[player] = nil
	end)
end

return Purchases
