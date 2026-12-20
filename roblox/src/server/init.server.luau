--!strict
-- Sky Island Factory: DIE Server-Einstiegsdatei. Zwei Phasen:
--   1. init() für alle Systeme (verdrahten, nicht warten)
--   2. start() für alle Systeme (Schleifen, Spieler-Events)
-- So ist jedes System fertig verdrahtet, bevor irgendeins loslegt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

type System = {
	init: (() -> ())?,
	start: (() -> ())?,
}

Net.setupServer()

local systems: { [string]: System } = {}
local folder = script:FindFirstChild("Systems")
for _, child in if folder then folder:GetChildren() else {} do
	if child:IsA("ModuleScript") then
		systems[child.Name] = (require :: any)(child)
	end
end

for name, system in systems do
	if system.init then
		local ok, err = pcall(system.init)
		if not ok then
			warn(`[Server] init von {name} fehlgeschlagen: {err}`)
		end
	end
end

for _, system in systems do
	if system.start then
		task.spawn(system.start)
	end
end

print("[SkyIslandFactory] Server gestartet")
