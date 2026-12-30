--!strict
-- TESTE TEMPORÁRIO: dá XP de cura e de escudo a cada 3 s, só no Studio. Apagar depois do teste.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ProgressionService = require(script.Parent.ProgressionService)

local INTERVAL = 3

if not RunService:IsStudio() then
	return
end

while true do
	task.wait(INTERVAL)
	for _, player in Players:GetPlayers() do
		-- Sem aliado de verdade: nil passa pela regra de não pontuar ajudando a si mesmo
		ProgressionService.rewardSupport(player, nil :: any, "Heal")
		ProgressionService.rewardSupport(player, nil :: any, "Shield")
	end
end
