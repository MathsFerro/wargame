--!strict
-- Entrada da câmera: alterna entre 1ª e 3ª pessoa, enquadra e balança a visão e, na 3ª,
-- gira o personagem com ela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)
local CameraFraming = require(script.Parent.CameraFraming)
local CameraMode = require(script.Parent.CameraMode)
local CameraModeButton = require(script.Parent.CameraModeButton)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)

local FRAMING_STEP_NAME = "CameraFraming"
local RENDER_STEP_NAME = "CameraMode"
-- Olhando quase na vertical não há direção horizontal confiável
local MIN_FLAT_LOOK = 0.001
-- Diferença entre as direções abaixo da qual o personagem já está virado para a câmera
local MIN_TURN = math.rad(0.1)

-- O que só existe enquanto o personagem está vivo
type Life = {
	humanoid: Humanoid,
	rootPart: BasePart,
	framing: CameraFraming.CameraFraming,
	diedConnection: RBXScriptConnection,
}

local player = Players.LocalPlayer
local button = CameraModeButton.new(player:WaitForChild("PlayerGui"))

local currentLife: Life? = nil

local function applyMode()
	local isThirdPerson = CameraMode.isThirdPerson()
	player.CameraMode = if isThirdPerson
		then Enum.CameraMode.Classic
		else Enum.CameraMode.LockFirstPerson

	if currentLife then
		currentLife.humanoid.AutoRotate = not isThirdPerson
	end
	if not isThirdPerson then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end

local function endLife()
	button:setVisible(false)

	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	life.diedConnection:Disconnect()
	life.framing:Destroy()
	life.humanoid.AutoRotate = true
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	currentLife = {
		humanoid = humanoid,
		rootPart = rootPart,
		framing = CameraFraming.new(humanoid, character, rootPart),
		diedConnection = humanoid.Died:Connect(endLife),
	}
	button:setVisible(CameraConfig.ThirdPerson.IsEnabled)
	applyMode()
end

local function updateFraming(deltaTime: number)
	if currentLife then
		currentLife.framing:update(deltaTime)
	end
end

local function followCamera()
	local life = currentLife
	local camera = workspace.CurrentCamera
	if not life or not camera or not CameraMode.isThirdPerson() then
		return
	end

	-- A câmera do Roblox solta o mouse fora da 1ª pessoa, então é preso de novo a cada frame.
	-- Com o menu aberto ele fica solto
	UserInputService.MouseBehavior = if SettingsMenuState.isOpen()
		then Enum.MouseBehavior.Default
		else Enum.MouseBehavior.LockCenter

	local flatLook = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
	if flatLook.Magnitude <= MIN_FLAT_LOOK then
		return
	end

	-- Escrever o CFrame à toa interfere na física e no que é replicado
	if (flatLook.Unit - life.rootPart.CFrame.LookVector).Magnitude > MIN_TURN then
		life.rootPart.CFrame = CFrame.lookAlong(life.rootPart.Position, flatLook)
	end
end

local function requestToggle()
	if not SettingsMenuState.isOpen() then
		CameraMode.toggle()
	end
end

-- Distância mínima igual à máxima: sem zoom. A 1ª pessoa ignora as duas
player.CameraMaxZoomDistance = CameraConfig.ThirdPerson.Distance
player.CameraMinZoomDistance = CameraConfig.ThirdPerson.Distance
applyMode()

CameraMode.onChanged(applyMode)
button:onPressed(requestToggle)
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if
		not isGameProcessed
		and currentLife
		and input.KeyCode == CameraConfig.ThirdPerson.ToggleKey
	then
		requestToggle()
	end
end)

-- Antes da câmera, para o enquadramento valer no mesmo frame
RunService:BindToRenderStep(FRAMING_STEP_NAME, Enum.RenderPriority.Camera.Value - 1, updateFraming)
-- Depois da câmera, para o personagem usar a visão do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, followCamera)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
