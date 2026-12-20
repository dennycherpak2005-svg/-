--!strict
-- Laden und Speichern der Spielstände über ProfileStore.
--  * Session-Lock: dasselbe Profil kann nie in zwei Servern offen sein (kein Dupe)
--  * Autosave und Speichern beim Server-Shutdown übernimmt ProfileStore selbst
--  * Neue Felder kommen über das Template (Reconcile), Strukturänderungen über MIGRATIONS
-- Andere Systeme lesen/ändern Daten nur über PlayerData.get und hören auf
-- PlayerData.Loaded / PlayerData.Releasing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Economy = require(ReplicatedStorage.Shared.Config.Economy)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)

type PlayerData = Types.PlayerData

local STORE_NAME = "PlayerData"
local CURRENT_VERSION = 1

local TEMPLATE: PlayerData = {
	version = CURRENT_VERSION,
	cash = Economy.STARTING_CASH,
	totalEarned = 0,
	rebirths = 0,
	purchased = {},
	stored = 0,
	stats = {
		playTime = 0,
		joins = 0,
	},
	settings = {
		music = true,
		sfx = true,
		vibration = true,
	},
	lastSeen = 0,
}

-- MIGRATIONS[n] hebt ein Profil von Version n auf n + 1.
-- Beispiel für später: MIGRATIONS[1] = function(data) data.coins = data.cash end
local MIGRATIONS: { [number]: (data: any) -> () } = {}

-- Nur die Teile der ProfileStore-API, die wir nutzen. So hängt der Rest des
-- Codes nicht an den Typen der Library.
type Profile = {
	Data: any,
	IsActive: (self: any) -> boolean,
	Reconcile: (self: any) -> (),
	EndSession: (self: any) -> (),
	AddUserId: (self: any, userId: number) -> (),
	OnSessionEnd: { Connect: (self: any, listener: () -> ()) -> any },
}

local store = ProfileStore.New(STORE_NAME, TEMPLATE :: any)

local profiles: { [Player]: Profile } = {}
local joinedAt: { [Player]: number } = {}

local PlayerData = {}

-- Feuert, sobald das Profil eines Spielers geladen und bereit ist.
PlayerData.Loaded = Signal.new() :: Signal.Signal<Player, PlayerData>
-- Feuert direkt bevor das Profil geschlossen wird. Handler dürfen nicht warten.
PlayerData.Releasing = Signal.new() :: Signal.Signal<Player, PlayerData>

function PlayerData.get(player: Player): PlayerData?
	local profile = profiles[player]
	if profile and profile:IsActive() then
		return profile.Data :: PlayerData
	end
	return nil
end

function PlayerData.isLoaded(player: Player): boolean
	return PlayerData.get(player) ~= nil
end

local function migrate(data: any)
	local version = if typeof(data.version) == "number" then data.version else 1
	while version < CURRENT_VERSION do
		local step = MIGRATIONS[version]
		assert(step, `Keine Migration von Version {version} vorhanden`)
		step(data)
		version += 1
	end
	data.version = version
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(
		`Player_{player.UserId}`,
		{
			-- Abbrechen, wenn der Spieler während des Ladens schon wieder weg ist
			Cancel = function(): boolean
				return player.Parent ~= Players
			end,
		} :: any
	) :: Profile?

	if profile == nil then
		if player.Parent == Players then
			player:Kick("Your data could not be loaded. Please rejoin in a moment.")
		end
		return
	end

	profile:AddUserId(player.UserId) -- DSGVO: Profil dem Nutzer zuordnen
	profile:Reconcile() -- fehlende Felder aus dem Template ergänzen
	migrate(profile.Data)

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		joinedAt[player] = nil
		if player.Parent == Players then
			player:Kick("Your data was opened on another server. Please rejoin.")
		end
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	local data = profile.Data :: PlayerData
	data.stats.joins += 1
	profiles[player] = profile
	joinedAt[player] = os.clock()
	PlayerData.Loaded:Fire(player, data)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile == nil then
		return
	end
	local data = profile.Data :: PlayerData
	PlayerData.Releasing:Fire(player, data)

	local started = joinedAt[player]
	if started then
		data.stats.playTime += math.floor(os.clock() - started)
	end
	data.lastSeen = os.time()

	profiles[player] = nil
	joinedAt[player] = nil
	profile:EndSession()
end

function PlayerData.start()
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Players.PlayerAdded:Connect(onPlayerAdded)
	-- Spieler, die schon da waren, bevor dieses Script lief (z. B. in Studio)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlayerData
