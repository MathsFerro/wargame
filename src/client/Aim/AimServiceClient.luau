--!strict
-- Envia ao server a inclinação da própria mira, só quando muda ou para repor um envio perdido.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)

local settings = CameraConfig.AimPitch
local SEND_INTERVAL = 1 / settings.SendRate

local events = ReplicatedStorage:WaitForChild("Events")
local updateAim = events:WaitForChild("UpdateAim") :: UnreliableRemoteEvent

local lastSentPitch = 0
local lastSendTime = 0

local AimServiceClient = {}

function AimServiceClient.send(pitch: number)
	local elapsed = os.clock() - lastSendTime
	if elapsed < SEND_INTERVAL then
		return
	end

	local hasChanged = math.abs(pitch - lastSentPitch) >= settings.SendThreshold
	if not hasChanged and elapsed < settings.ResendInterval then
		return
	end

	lastSentPitch = pitch
	lastSendTime = os.clock()
	updateAim:FireServer(pitch)
end

return table.freeze(AimServiceClient)
