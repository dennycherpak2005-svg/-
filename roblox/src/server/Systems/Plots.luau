--!strict
-- Inseln: zuweisen, aus dem Profil aufbauen, beim Verlassen freigeben.
-- Spieler werden beim Spawnen auf ihre Insel gesetzt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Config.Items)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)
local Placeholders = require(script.Parent.Placeholders)
local PlayerData = require(script.Parent.PlayerData)

type ItemDef = Types.ItemDef

export type PlotRecord = {
	id: number,
	model: Model,
	origin: CFrame, -- Inselmitte auf der Oberkante, +Z zeigt zum Spawn
	spawn: BasePart,
	collector: BasePart,
	items: Folder,
	pads: Folder,
	ownerLabel: TextLabel?,
	owner: Player?,
}

local records: { PlotRecord } = {}
local byPlayer: { [Player]: PlotRecord } = {}

local Plots = {}

-- (player, record) nachdem die Insel zugewiesen und aufgebaut ist
Plots.PlotAssigned = Signal.new() :: Signal.Signal<Player, PlotRecord>
-- (player, record) bevor die Insel geleert wird
Plots.PlotReleased = Signal.new() :: Signal.Signal<Player, PlotRecord>

local function expectChild(parent: Instance, name: string, className: string): any
	local child = parent:FindFirstChild(name)
	assert(child and child:IsA(className), `{parent:GetFullName()}.{name} ({className}) fehlt`)
	return child
end

local function makeRecord(model: Model): PlotRecord
	local base = expectChild(model, "Base", "BasePart") :: BasePart
	local spawnPart = expectChild(model, "Spawn", "BasePart") :: BasePart
	local sign = spawnPart:FindFirstChild("OwnerSign")
	local label = if sign then sign:FindFirstChildWhichIsA("TextLabel") else nil
	return {
		id = model:GetAttribute("PlotId") :: number,
		model = model,
		origin = base.CFrame * CFrame.new(0, base.Size.Y / 2, 0),
		spawn = spawnPart,
		collector = expectChild(model, "Collector", "BasePart") :: BasePart,
		items = expectChild(model, "Items", "Folder") :: Folder,
		pads = expectChild(model, "Pads", "Folder") :: Folder,
		ownerLabel = label,
		owner = nil,
	}
end

function Plots.get(player: Player): PlotRecord?
	return byPlayer[player]
end

function Plots.all(): { PlotRecord }
	return records
end

-- Weltposition eines Punktes relativ zur Inselmitte.
function Plots.toWorld(record: PlotRecord, localPosition: Vector3): CFrame
	return record.origin * CFrame.new(localPosition)
end

-- Ein Teil auf die Insel stellen. `fresh` = gerade gekauft (Client spielt Effekt).
function Plots.placeItem(record: PlotRecord, def: ItemDef, fresh: boolean): Model
	local model = Placeholders.getItemTemplate(def):Clone()
	model.Name = def.id
	model:SetAttribute("ItemId", def.id)
	model:SetAttribute("Kind", def.kind)
	model:SetAttribute("Fresh", fresh)
	if def.dropInterval then
		model:SetAttribute("DropInterval", def.dropInterval)
		model:SetAttribute("DropColor", def.color)
	end
	model:PivotTo(
		Plots.toWorld(record, def.position) * CFrame.Angles(0, math.rad(def.rotationY), 0)
	)
	model.Parent = record.items
	return model
end

local function teleportToPlot(player: Player, record: PlotRecord)
	local character = player.Character
	if character == nil then
		return
	end
	local target = record.spawn.CFrame + Vector3.new(0, 4, 0)
	-- Mit StreamingEnabled zuerst die Insel beim Client laden, dann versetzen
	pcall(function()
		player:RequestStreamAroundAsync(target.Position, 5)
	end)
	if character.Parent then
		character:PivotTo(target)
	end
end

local function assign(player: Player, data: Types.PlayerData)
	if byPlayer[player] then
		return
	end
	local record: PlotRecord? = nil
	for _, candidate in records do
		if candidate.owner == nil then
			record = candidate
			break
		end
	end
	if record == nil then
		-- Mehr Spieler als Inseln: Servergröße in den Spieleinstellungen auf PLOT_COUNT setzen
		warn(`[Plots] Keine freie Insel für {player.Name}`)
		player:Kick("This server is full. Please join another one.")
		return
	end

	record.owner = player
	byPlayer[player] = record
	record.model:SetAttribute("OwnerUserId", player.UserId)
	record.model:SetAttribute("OwnerName", player.DisplayName)
	if record.ownerLabel then
		record.ownerLabel.Text = `{player.DisplayName}'s Island`
	end
	player:SetAttribute("PlotId", record.id)

	-- Gekaufte Teile in Katalog-Reihenfolge wieder aufbauen
	for _, def in Items.list do
		if data.purchased[def.id] then
			Plots.placeItem(record, def, false)
		end
	end

	Plots.PlotAssigned:Fire(player, record)

	player.CharacterAdded:Connect(function()
		task.defer(teleportToPlot, player, record)
	end)
	task.spawn(teleportToPlot, player, record)
end

local function release(player: Player)
	local record = byPlayer[player]
	if record == nil then
		return
	end
	Plots.PlotReleased:Fire(player, record)
	byPlayer[player] = nil
	record.owner = nil
	record.items:ClearAllChildren()
	record.pads:ClearAllChildren()
	record.model:SetAttribute("OwnerUserId", nil)
	record.model:SetAttribute("OwnerName", nil)
	if record.ownerLabel then
		record.ownerLabel.Text = "Free Island"
	end
end

function Plots.init()
	for _, model in Placeholders.ensureWorld() do
		table.insert(records, makeRecord(model))
	end
	PlayerData.Loaded:Connect(assign)
	Players.PlayerRemoving:Connect(release)
end

return Plots
