--!strict
-- Entrada do binóculo no client: zoom (botão direito ou "Zoom"), "Fire" ou clique segurado, a
-- previsão da barra e os losangos. Quem marca é o server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local BinocularsHud = require(script.Parent.BinocularsHud)
local BinocularsMarks = require(script.Parent.BinocularsMarks)
local BinocularsServiceClient = require(script.Parent.BinocularsServiceClient)
local BinocularsState = require(script.Parent.BinocularsState)
local BinocularsZoom = require(script.Parent.BinocularsZoom)
local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local MatchState = require(script.Parent.Parent.Match.MatchState)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)

local TOOL_NAME = GadgetConfig.Gadgets.Binoculars.Id
local RENDER_STEP_NAME = "Binoculars"

local player = Players.LocalPlayer
local hud = BinocularsHud.new(player:WaitForChild("PlayerGui"))
local marks = BinocularsMarks.new()
local zoom = BinocularsZoom.new(function(progress)
	hud:setZoomProgress(progress)
end)

-- O toque ou o clique que está segurando
local pressInput: InputObject? = nil
local progress = 0
local wasHolding = false
-- O zoom pedido, que vale enquanto o item estiver na mão
local isZoomRequested = false
local drawEndTime = 0
local nextAimTime = 0

-- O personagem, se o jogador está vivo com o binóculo na mão e pode usá-lo: em uma escada, não
local function findHolder(): Model?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid or humanoid.Health <= 0 or LadderState.isClimbing() then
		return nil
	end

	return if character:FindFirstChild(TOOL_NAME) then character else nil
end

local function setProgress(value: number)
	progress = value
	hud:setProgress(value)
end

-- A barra não zera aqui: o update a esvazia depressa
local function release()
	if pressInput then
		pressInput = nil
		SprintState.setActionHeld("Binoculars", false)
		BinocularsServiceClient.setHeld(false)
	end
end

local function sendAim(camera: Camera)
	nextAimTime = os.clock() + BinocularsConfig.AimSendInterval
	BinocularsServiceClient.sendAim(camera.CFrame.LookVector)
end

local function press(input: InputObject)
	local camera = workspace.CurrentCamera
	-- Só com o zoom se marca
	if pressInput or not BinocularsState.isZoomed() or not camera then
		return
	end

	pressInput = input
	SprintState.setActionHeld("Binoculars", true)
	setProgress(0)
	SprintState.interrupt()
	-- A mira antes, para o server já a ter quando começar a contar
	sendAim(camera)
	BinocularsServiceClient.setHeld(true)
end

-- Enche como o server enche. Cheia, espera a confirmação dele
local function fill(camera: Camera, deltaTime: number)
	-- A cada frame, para o Shift segurado não voltar a correr no meio do aperto
	SprintState.interrupt()
	if os.clock() >= nextAimTime then
		sendAim(camera)
	end

	if os.clock() >= drawEndTime then
		setProgress(math.min(progress + deltaTime / BinocularsConfig.FillDuration, 1))
	end
end

local function drain(deltaTime: number)
	if progress > 0 then
		setProgress(math.max(progress - deltaTime / BinocularsConfig.ResetDuration, 0))
	end
end

local function toggleZoom()
	if ActionLock.isLocked() or not findHolder() then
		return
	end

	isZoomRequested = not isZoomRequested
	if isZoomRequested then
		SprintState.interrupt()
	end
end

local function update(deltaTime: number)
	local isHolding = findHolder() ~= nil
	local camera = workspace.CurrentCamera
	if isHolding ~= wasHolding then
		wasHolding = isHolding
		drawEndTime = os.clock() + GadgetConfig.DrawDuration
		hud:setHolding(isHolding)
	end

	if not isHolding then
		isZoomRequested = false
	end

	zoom:setZoomed(
		isZoomRequested
			and not SprintState.isSprinting()
			and not ActionLock.isLocked()
			and not CameraMode.isThirdPerson()
	)
	hud:setZoomOn(BinocularsState.isZoomed())

	-- Guardar, morrer, correr, menu e tirar o zoom interrompem o aperto
	if not BinocularsState.isZoomed() then
		release()
	end

	if pressInput and camera then
		fill(camera, deltaTime)
	else
		drain(deltaTime)
	end
end

UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		press(input)
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		toggleZoom()
	end
end)

-- Sem filtrar isGameProcessed: o dedo pode ser solto sobre qualquer elemento
UserInputService.InputEnded:Connect(function(input)
	local pressed = pressInput
	if not pressed then
		return
	end

	local isMouseRelease = input.UserInputType == Enum.UserInputType.MouseButton1
		and pressed.UserInputType == Enum.UserInputType.MouseButton1
	if input == pressed or isMouseRelease then
		release()
	end
end)

UserInputService.WindowFocusReleased:Connect(release)
ActionLock.onLocked(release)
hud:onFirePressed(press)
hud:onZoomPressed(toggleZoom)

BinocularsServiceClient.onMarkCompleted(function()
	setProgress(0)
end)
BinocularsServiceClient.onEnemyMarked(function(target)
	marks:add(target)
end)
-- As marcas são do time: quem troca de time deixa de vê-las
player:GetPropertyChangedSignal("Team"):Connect(function()
	marks:clear()
end)

-- No fim da partida o mapa é limpo, e as marcas saem junto
MatchState.onChanged(function()
	if MatchState.isIntermission() then
		marks:clear()
	end
end)

-- Depois da câmera e antes do item na tela, para a mira e o zoom serem os do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, update)
