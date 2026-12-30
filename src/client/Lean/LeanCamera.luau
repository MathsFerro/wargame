--!strict
-- Giro da câmera de quem está inclinado. O deslocamento para o lado é do CameraFraming.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local LeanConfig = require(ReplicatedStorage.Shared.LeanConfig)
local LeanState = require(script.Parent.LeanState)

local LeanCamera = {}

-- Uma vez por frame, depois de a câmera do Roblox refazer o CFrame: assim o giro não acumula
function LeanCamera.roll()
	local camera = workspace.CurrentCamera
	local offset = LeanState.getOffset()
	if offset == 0 or not camera or camera.CameraType ~= Enum.CameraType.Custom then
		return
	end

	if not CameraMode.isThirdPerson() then
		camera.CFrame *= CFrame.Angles(0, 0, -LeanConfig.CameraRoll * offset)
	end
end

return table.freeze(LeanCamera)
