--!strict
-- Regra da inclinação da mira: limita o ângulo e o publica no personagem para os clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)

local settings = CameraConfig.AimPitch

export type Response = { Success: boolean, Message: string }

local lastUpdateTimes: { [Player]: number } = {}

local AimService = {}

-- pitch já chega como número finito, validado pelo controller
function AimService.update(player: Player, pitch: number): Response
	local now = os.clock()
	local lastUpdateTime = lastUpdateTimes[player]
	if lastUpdateTime and now - lastUpdateTime < settings.MinReceiveInterval then
		return { Success = false, Message = "Aiming too fast" }
	end

	local character = CharacterModule.findAlive(player)
	if not character then
		return { Success = false, Message = "You can't aim right now" }
	end

	lastUpdateTimes[player] = now
	character:SetAttribute(
		settings.AttributeName,
		math.clamp(pitch, -settings.MaxAngle, settings.MaxAngle)
	)

	return { Success = true, Message = "Aim updated" }
end

function AimService.init()
	Players.PlayerRemoving:Connect(function(player)
		lastUpdateTimes[player] = nil
	end)
end

return table.freeze(AimService)
