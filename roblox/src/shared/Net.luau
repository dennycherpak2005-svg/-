--!strict
-- Dünner Wrapper um RemoteEvents:
--  * nur der Server erstellt Remotes (Net.setupServer, einmal beim Start)
--  * jeder Client→Server-Handler läuft durch ein Rate-Limit
--  * Remote-Namen sind getypt (Remotes.RemoteName)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(script.Parent.Remotes)

type RemoteName = Remotes.RemoteName

export type RateLimit = {
	perSecond: number, -- wie viele Aufrufe pro Sekunde nachgefüllt werden
	burst: number, -- wie viele Aufrufe auf einmal erlaubt sind
}

local FOLDER_NAME = "Remotes"
local WAIT_TIMEOUT = 30

local remotes: { [string]: RemoteEvent } = {}

local Net = {}

function Net.setupServer()
	assert(RunService:IsServer(), "Net.setupServer nur auf dem Server aufrufen")
	assert(ReplicatedStorage:FindFirstChild(FOLDER_NAME) == nil, "Remotes existieren schon")

	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in Remotes.NAMES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		remotes[name] = remote
	end
	folder.Parent = ReplicatedStorage
end

local function getRemote(name: RemoteName): RemoteEvent
	local cached = remotes[name]
	if cached then
		return cached
	end
	assert(RunService:IsClient(), `Remote {name} fehlt: Net.setupServer() wurde nicht aufgerufen`)

	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME, WAIT_TIMEOUT)
	assert(folder, "Remotes-Ordner kam nicht an")
	local remote = folder:WaitForChild(name, WAIT_TIMEOUT)
	assert(remote and remote:IsA("RemoteEvent"), `Remote {name} kam nicht an`)
	remotes[name] = remote
	return remote
end

-- Server → ein Client
function Net.fireClient(name: RemoteName, player: Player, ...: any)
	getRemote(name):FireClient(player, ...)
end

-- Server → alle Clients
function Net.fireAllClients(name: RemoteName, ...: any)
	getRemote(name):FireAllClients(...)
end

-- Client: auf Server-Nachrichten hören
function Net.onClient(name: RemoteName, handler: (...any) -> ()): RBXScriptConnection
	return getRemote(name).OnClientEvent:Connect(handler)
end

-- Client → Server
function Net.fireServer(name: RemoteName, ...: any)
	getRemote(name):FireServer(...)
end

-- Server: auf Client-Anfragen hören, mit Token-Bucket pro Spieler.
-- Die Argumente sind ungeprüft (`unknown`) und müssen im Handler validiert werden.
function Net.onServer(
	name: RemoteName,
	limit: RateLimit,
	handler: (player: Player, ...unknown) -> ()
): RBXScriptConnection
	assert(RunService:IsServer(), "Net.onServer nur auf dem Server")
	type Bucket = { tokens: number, last: number }
	local buckets: { [Player]: Bucket } = {}

	Players.PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return getRemote(name).OnServerEvent:Connect(function(player: Player, ...: unknown)
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { tokens = limit.burst, last = now }
			buckets[player] = bucket
		end
		bucket.tokens = math.min(limit.burst, bucket.tokens + (now - bucket.last) * limit.perSecond)
		bucket.last = now
		if bucket.tokens < 1 then
			return -- zu viele Anfragen: still verwerfen
		end
		bucket.tokens -= 1
		handler(player, ...)
	end)
end

return table.freeze(Net)
