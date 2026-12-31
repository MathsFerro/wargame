--!strict
-- A morte do próprio jogador, pelo que o server publica. Completa o Humanoid.Died, que não dispara
-- aqui na queda do mapa: na morte comum os dois avisam. O fim da partida não é morte.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local player = Players.LocalPlayer

local LocalDeath = {}

function LocalDeath.observe(callback: () -> ()): RBXScriptConnection
	return player:GetAttributeChangedSignal(TeamConfig.DeadAttribute):Connect(function()
		if player:GetAttribute(TeamConfig.DeadAttribute) then
			callback()
		end
	end)
end

return table.freeze(LocalDeath)
