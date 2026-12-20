--!strict
-- Platzhalter aus Code, solange es keine echten Models gibt.
--  * Inseln: Workspace.Plots.Plot1..N (nur wenn sie fehlen)
--  * Lobby mit SpawnLocation (nur wenn keine SpawnLocation existiert)
--  * Teile: ServerStorage.PlotTemplate.Items.<ItemId> (nur wenn das Model fehlt)
--
-- Ein echtes Model ersetzt einen Platzhalter, indem es am gleichen Ort liegt und
-- gleich heißt. Für Teile gilt: Pivot = Mitte des Teils, Dropper brauchen eine
-- Attachment "Outlet" (dort fallen die Drops raus), das Förderband braucht
-- Attachments "Start" und "End" auf der Bandoberfläche.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Shared.Config.Economy)
local Types = require(ReplicatedStorage.Shared.Types)

type ItemDef = Types.ItemDef

type PartProps = {
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?,
	canCollide: boolean?,
	transparency: number?,
	parent: Instance,
}

local function makePart(props: PartProps): Part
	local part = Instance.new("Part")
	part.Name = props.name
	part.Size = props.size
	part.CFrame = props.cframe
	part.Color = props.color
	part.Material = props.material or Enum.Material.SmoothPlastic
	if props.shape then
		part.Shape = props.shape
	end
	part.Anchored = true
	part.CanCollide = if props.canCollide == nil then true else props.canCollide
	part.Transparency = props.transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = props.parent
	return part
end

local function addAttachment(parent: BasePart, name: string, offset: Vector3): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = offset
	attachment.Parent = parent
	return attachment
end

local function getOrCreateFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing then
		assert(existing:IsA("Folder"), `{existing:GetFullName()} muss ein Folder sein`)
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

---------------------------------------------------------------------------
-- Teile
---------------------------------------------------------------------------

local function buildConveyor(model: Model, def: ItemDef)
	local length = def.size.X
	local belt = makePart({
		name = "Belt",
		size = def.size,
		cframe = CFrame.identity,
		color = def.color,
		material = Enum.Material.DiamondPlate,
		parent = model,
	})
	local top = def.size.Y / 2
	addAttachment(belt, "Start", Vector3.new(-length / 2, top, 0))
	addAttachment(belt, "End", Vector3.new(length / 2, top, 0))

	for _, side in { -1, 1 } do
		makePart({
			name = "Rail",
			size = Vector3.new(length, 1, 0.5),
			cframe = CFrame.new(0, top + 0.25, side * (def.size.Z / 2 + 0.25)),
			color = Color3.fromRGB(230, 180, 40),
			material = Enum.Material.Metal,
			parent = model,
		})
	end

	makePart({
		name = "Hopper",
		size = Vector3.new(4, 4, def.size.Z),
		cframe = CFrame.new(length / 2 + 2, 1.25, 0),
		color = Color3.fromRGB(40, 40, 45),
		material = Enum.Material.Metal,
		parent = model,
	})
	model.PrimaryPart = belt
end

local function buildDropper(model: Model, def: ItemDef)
	local body = makePart({
		name = "Body",
		size = def.size,
		cframe = CFrame.identity,
		color = def.color,
		material = Enum.Material.Metal,
		parent = model,
	})
	-- Das Band liegt 6 Studs südlich der Dropper-Mitte (siehe Config/Items)
	local beltOffsetZ = 6
	makePart({
		name = "Arm",
		size = Vector3.new(2, 1.5, beltOffsetZ - def.size.Z / 2 + 0.5),
		cframe = CFrame.new(0, 3, (def.size.Z / 2 + beltOffsetZ) / 2),
		color = Color3.fromRGB(70, 70, 80),
		material = Enum.Material.Metal,
		parent = model,
	})
	local nozzle = makePart({
		name = "Nozzle",
		size = Vector3.new(2.4, 1.4, 2.4),
		cframe = CFrame.new(0, 2, beltOffsetZ),
		color = def.color:Lerp(Color3.new(0, 0, 0), 0.35),
		material = Enum.Material.Metal,
		parent = model,
	})
	addAttachment(nozzle, "Outlet", Vector3.new(0, -0.8, 0))
	model.PrimaryPart = body
end

local function buildRefiner(model: Model, def: ItemDef)
	local halfDepth = def.size.Z / 2
	local beam = makePart({
		name = "Beam",
		size = Vector3.new(def.size.X, 1.5, def.size.Z),
		cframe = CFrame.new(0, def.size.Y / 2 - 0.75, 0),
		color = Color3.fromRGB(55, 55, 65),
		material = Enum.Material.Metal,
		parent = model,
	})
	for _, side in { -1, 1 } do
		makePart({
			name = "Pillar",
			size = Vector3.new(def.size.X, def.size.Y, 1),
			cframe = CFrame.new(0, 0, side * (halfDepth - 0.5)),
			color = Color3.fromRGB(55, 55, 65),
			material = Enum.Material.Metal,
			parent = model,
		})
	end
	makePart({
		name = "Glow",
		size = Vector3.new(def.size.X - 0.4, 0.3, def.size.Z - 3),
		cframe = CFrame.new(0, def.size.Y / 2 - 1.65, 0),
		color = def.color,
		material = Enum.Material.Neon,
		canCollide = false,
		parent = model,
	})
	model.PrimaryPart = beam
end

local function buildDecor(model: Model, def: ItemDef)
	local main = makePart({
		name = "Main",
		size = def.size,
		cframe = CFrame.identity,
		color = def.color,
		material = Enum.Material.WoodPlanks,
		parent = model,
	})
	local top = def.size.Y / 2

	if string.find(def.id, "^tree") then
		main.Material = Enum.Material.Wood
		makePart({
			name = "Leaves",
			size = Vector3.new(10, 10, 10),
			cframe = CFrame.new(0, top + 3, 0),
			color = Color3.fromRGB(70, 170, 80),
			material = Enum.Material.Grass,
			shape = Enum.PartType.Ball,
			parent = model,
		})
	elseif string.find(def.id, "^lantern") then
		main.Material = Enum.Material.Metal
		main.Color = Color3.fromRGB(50, 50, 55)
		local lamp = makePart({
			name = "Lamp",
			size = Vector3.new(2, 2, 2),
			cframe = CFrame.new(0, top + 1, 0),
			color = def.color,
			material = Enum.Material.Neon,
			canCollide = false,
			parent = model,
		})
		local light = Instance.new("PointLight")
		light.Range = 18
		light.Brightness = 2
		light.Color = def.color
		light.Parent = lamp
	elseif string.find(def.id, "^lighthouse") then
		main.Material = Enum.Material.SmoothPlastic
		for i = 1, 2 do
			makePart({
				name = "Stripe",
				size = def.size + Vector3.new(0.2, -def.size.Y + 2, 0.2),
				cframe = CFrame.new(0, -top + i * (def.size.Y / 3), 0),
				color = Color3.fromRGB(210, 50, 50),
				parent = model,
			})
		end
		local lamp = makePart({
			name = "Lamp",
			size = Vector3.new(4, 3, 4),
			cframe = CFrame.new(0, top + 1.5, 0),
			color = Color3.fromRGB(255, 240, 170),
			material = Enum.Material.Neon,
			parent = model,
		})
		local light = Instance.new("PointLight")
		light.Range = 40
		light.Brightness = 3
		light.Parent = lamp
	end
	model.PrimaryPart = main
end

local BUILDERS: { [Types.ItemKind]: (Model, ItemDef) -> () } = {
	Conveyor = buildConveyor,
	Dropper = buildDropper,
	Refiner = buildRefiner,
	Decor = buildDecor,
}

local Placeholders = {}

-- Liefert das Template eines Teils: das echte Model, sonst einen Platzhalter.
function Placeholders.getItemTemplate(def: ItemDef): Model
	local templates = getOrCreateFolder(ServerStorage, "PlotTemplate")
	local items = getOrCreateFolder(templates, "Items")

	local existing = items:FindFirstChild(def.id)
	if existing then
		assert(existing:IsA("Model"), `PlotTemplate.Items.{def.id} muss ein Model sein`)
		return existing
	end

	local model = Instance.new("Model")
	model.Name = def.id
	BUILDERS[def.kind](model, def)
	model.WorldPivot = CFrame.identity
	model.Parent = items
	return model
end

---------------------------------------------------------------------------
-- Inseln und Lobby
---------------------------------------------------------------------------

local function buildPlot(id: number, cframe: CFrame, parent: Instance): Model
	local size = Economy.PLOT_SIZE
	local model = Instance.new("Model")
	model.Name = `Plot{id}`
	model:SetAttribute("PlotId", id)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local base = makePart({
		name = "Base",
		size = size,
		cframe = cframe * CFrame.new(0, -size.Y / 2, 0),
		color = Color3.fromRGB(95, 185, 90),
		material = Enum.Material.Grass,
		parent = model,
	})
	makePart({
		name = "Rock",
		size = Vector3.new(size.X * 0.8, 18, size.Z * 0.8),
		cframe = cframe * CFrame.new(0, -size.Y - 9, 0),
		color = Color3.fromRGB(120, 110, 100),
		material = Enum.Material.Slate,
		parent = model,
	})
	local spawnPad = makePart({
		name = "Spawn",
		size = Vector3.new(8, 1, 8),
		cframe = cframe * CFrame.new(0, 0.5, size.Z / 2 - 8),
		color = Color3.fromRGB(120, 190, 255),
		material = Enum.Material.SmoothPlastic,
		parent = model,
	})
	makePart({
		name = "Collector",
		size = Vector3.new(8, 1, 8),
		cframe = cframe * CFrame.new(0, 0.5, 28),
		color = Color3.fromRGB(255, 200, 50),
		material = Enum.Material.Neon,
		parent = model,
	})

	local sign = Instance.new("BillboardGui")
	sign.Name = "OwnerSign"
	sign.Size = UDim2.fromScale(14, 3)
	sign.StudsOffset = Vector3.new(0, 8, 0)
	sign.MaxDistance = 250
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = "Free Island"
	label.Parent = sign
	sign.Parent = spawnPad

	getOrCreateFolder(model, "Items")
	getOrCreateFolder(model, "Pads")

	model.PrimaryPart = base
	model.Parent = parent
	return model
end

-- Legt fehlende Inseln und die Lobby an und gibt alle Insel-Models zurück,
-- sortiert nach PlotId.
function Placeholders.ensureWorld(): { Model }
	local center = Vector3.new(0, Economy.PLOT_HEIGHT, 0)
	local plotsFolder = getOrCreateFolder(workspace, "Plots")

	for id = 1, Economy.PLOT_COUNT do
		if plotsFolder:FindFirstChild(`Plot{id}`) == nil then
			local angle = (id - 1) / Economy.PLOT_COUNT * math.pi * 2
			local position = center
				+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * Economy.PLOT_RING_RADIUS
			local outward = (position - center).Unit
			-- -Z zeigt nach außen, also zeigt +Z (Spawn-Seite) zur Lobby
			local cframe = CFrame.lookAt(position, position + outward)
			buildPlot(id, cframe, plotsFolder)
		end
	end

	if workspace:FindFirstChildWhichIsA("SpawnLocation", true) == nil then
		local lobby = Instance.new("Model")
		lobby.Name = "Lobby"
		makePart({
			name = "Platform",
			size = Vector3.new(40, 2, 40),
			cframe = CFrame.new(center - Vector3.new(0, 1, 0)),
			color = Color3.fromRGB(200, 220, 255),
			material = Enum.Material.SmoothPlastic,
			parent = lobby,
		})
		local spawnLocation = Instance.new("SpawnLocation")
		spawnLocation.Name = "LobbySpawn"
		spawnLocation.Size = Vector3.new(8, 1, 8)
		spawnLocation.CFrame = CFrame.new(center + Vector3.new(0, 0.5, 0))
		spawnLocation.Anchored = true
		spawnLocation.Neutral = true
		spawnLocation.Duration = 0
		spawnLocation.Parent = lobby
		lobby.Parent = workspace
	end

	local plots: { Model } = {}
	for _, child in plotsFolder:GetChildren() do
		if child:IsA("Model") and typeof(child:GetAttribute("PlotId")) == "number" then
			table.insert(plots, child)
		end
	end
	table.sort(plots, function(a, b)
		return (a:GetAttribute("PlotId") :: number) < (b:GetAttribute("PlotId") :: number)
	end)
	return plots
end

return Placeholders
