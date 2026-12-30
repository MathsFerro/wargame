--!strict
-- Ponto único do fator de sensibilidade da câmera: multiplica a rotação que os PlayerScripts leem.
-- O CameraInput é interno do Roblox e pode mudar: se não for achado, a câmera fica como está.
-- MouseDeltaSensitivity não serve: os PlayerScripts com Input Action System não o aplicam.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local BinocularsState = require(script.Parent.Parent.Binoculars.BinocularsState)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsState = require(script.Parent.SettingsState)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local NORMAL_SETTING = "CameraSensitivity"
local AIM_SETTING = "AimSensitivity"

local CameraSensitivity = {}

-- As setas giram a câmera pela mesma leitura, mas ficam fora do ajuste
local function isTurningWithKeys(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.Left)
		or UserInputService:IsKeyDown(Enum.KeyCode.Right)
end

local function getFactor(): number
	local preferredInput = UserInputService.PreferredInput
	if preferredInput == Enum.PreferredInput.Gamepad or isTurningWithKeys() then
		return 1
	end

	local isAiming = AimDownSightsState.isAiming()
	local isZoomed = isAiming or BinocularsState.isZoomed()
	local name = if isZoomed then AIM_SETTING else NORMAL_SETTING
	local scale = if isAiming then ViewModelHands.getAimSensitivityScale() else 1

	return (SettingsState.get(name) :: number) / 100 * scale
end

-- O PlayerModule fica em PlayerScripts ou, nos PlayerScripts novos, em StarterPlayer
local function findCameraInput(): Instance?
	local playerScripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
		or StarterPlayer:FindFirstChild("PlayerModule")
	local cameraModule = playerModule and playerModule:FindFirstChild("CameraModule")

	return cameraModule and cameraModule:FindFirstChild("CameraInput")
end

local function waitForCameraInput(): ModuleScript?
	local deadline = os.clock() + SettingsConfig.CameraInputTimeout
	repeat
		local found = findCameraInput()
		if found and found:IsA("ModuleScript") then
			return found
		end
		task.wait()
	until os.clock() > deadline

	return nil
end

-- Chamar uma única vez. Pausa a thread até os PlayerScripts aparecerem
function CameraSensitivity.install()
	local moduleScript = waitForCameraInput()
	if not moduleScript then
		warn("[Settings] CameraInput não encontrado: a sensibilidade não será aplicada")
		return
	end

	local isOk, cameraInput = pcall(require, moduleScript :: any)
	if not isOk or typeof(cameraInput.getRotation) ~= "function" then
		warn(`[Settings] CameraInput mudou: a sensibilidade não será aplicada ({cameraInput})`)
		return
	end

	local getRotation = cameraInput.getRotation
	-- Repassa os extras: o VehicleCamera dos PlayerScripts antigos chama getRotation(dt, true)
	cameraInput.getRotation = function(deltaTime: number, ...: any): Vector2
		return getRotation(deltaTime, ...) * getFactor()
	end
end

return table.freeze(CameraSensitivity)
