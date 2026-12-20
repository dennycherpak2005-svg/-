--!strict
-- Sky Island Factory: DIE Client-Einstiegsdatei. Gleiche zwei Phasen wie auf
-- dem Server: init() für alle Controller, danach start().
-- Module ohne init/start (z. B. Juice) werden nur geladen.

type Controller = {
	init: (() -> ())?,
	start: (() -> ())?,
}

local controllers: { [string]: Controller } = {}
local folder = script:FindFirstChild("Controllers")
for _, child in if folder then folder:GetChildren() else {} do
	if child:IsA("ModuleScript") then
		controllers[child.Name] = (require :: any)(child)
	end
end

for name, controller in controllers do
	if controller.init then
		local ok, err = pcall(controller.init)
		if not ok then
			warn(`[Client] init von {name} fehlgeschlagen: {err}`)
		end
	end
end

for _, controller in controllers do
	if controller.start then
		task.spawn(controller.start)
	end
end

print("[SkyIslandFactory] Client gestartet")
