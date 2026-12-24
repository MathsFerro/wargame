--!strict
-- Modo de câmera escolhido pelo jogador local. Vale até ele trocar, inclusive após o respawn.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)

local isThirdPerson = false
local changed = Instance.new("BindableEvent")

local CameraMode = {}

function CameraMode.isThirdPerson(): boolean
	return isThirdPerson
end

function CameraMode.toggle()
	if not CameraConfig.ThirdPerson.IsEnabled then
		return
	end

	isThirdPerson = not isThirdPerson
	changed:Fire()
end

function CameraMode.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(CameraMode)
