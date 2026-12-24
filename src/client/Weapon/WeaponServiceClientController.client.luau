--!strict
-- Entrada da arma no client: câmera em 1ª pessoa, gatilho, recarga e atualização visual.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CameraSway = require(script.Parent.Parent.Camera.CameraSway)
local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
local PickaxeConfig = require(ReplicatedStorage.Shared.PickaxeConfig)
local ViewModel = require(script.Parent.ViewModel)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponHud = require(script.Parent.WeaponHud)
local WeaponServiceClient = require(script.Parent.WeaponServiceClient)

local SHOT_INTERVAL = 1 / WeaponConfig.FireRate
-- Atraso que o próximo tiro pode compensar. Usa só metade da tolerância do server,
-- e a outra metade fica para a variação de rede
local MAX_CATCH_UP = WeaponConfig.FireRateTolerance / 2
local RENDER_STEP_NAME = "Weapon"

-- O que só existe enquanto o personagem está vivo
type Life = {
	humanoid: Humanoid,
	tracker: MovementTracker.MovementTracker,
	cameraSway: CameraSway.CameraSway,
	diedConnection: RBXScriptConnection,
	toolConnections: { RBXScriptConnection },
}

local player = Players.LocalPlayer
player.CameraMode = Enum.CameraMode.LockFirstPerson
-- A mira própria substitui o cursor
UserInputService.MouseIconEnabled = false

local hud = WeaponHud.new(player:WaitForChild("PlayerGui"))
local viewModel = ViewModel.new()
-- O primeiro personagem demora a nascer, porque o server define o time antes
hud:setAlive(false)

local currentLife: Life? = nil
local triggerInput: InputObject? = nil
local nextShotTime = 0
-- Guardada enquanto a picareta está na mão
local isStowed = false
-- Cópia do estado do server, usada para o contador e para não pedir tiro sem bala
local ammo = 0
local isReloading = false

local function endLife()
	triggerInput = nil
	hud:setAlive(false)

	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	life.diedConnection:Disconnect()
	for _, connection in life.toolConnections do
		connection:Disconnect()
	end
	life.tracker:Destroy()
	life.cameraSway:Destroy()
	viewModel:unequip()
end

local function refreshStowed(character: Model)
	isStowed = character:FindFirstChild(PickaxeConfig.ToolName) ~= nil
	hud:setStowed(isStowed)

	if isStowed then
		triggerInput = nil
		viewModel:unequip()
		return
	end

	viewModel:equip()
end

local function watchStowed(character: Model): { RBXScriptConnection }
	local function onChildChanged(child: Instance)
		if child.Name == PickaxeConfig.ToolName then
			refreshStowed(character)
		end
	end

	return {
		character.ChildAdded:Connect(onChildChanged),
		character.ChildRemoved:Connect(onChildChanged),
	}
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	hud:setAlive(true)
	refreshStowed(character)
	currentLife = {
		humanoid = humanoid,
		tracker = MovementTracker.new(humanoid, rootPart),
		cameraSway = CameraSway.new(humanoid),
		diedConnection = humanoid.Died:Connect(endLife),
		toolConnections = watchStowed(character),
	}
end

local function tryFire(life: Life)
	local camera = workspace.CurrentCamera
	local now = os.clock()
	if not camera or isReloading or ammo <= 0 or now < nextShotTime then
		return
	end

	if life.humanoid.Health <= 0 then
		return
	end

	-- Soma ao horário previsto para o arredondamento dos frames não reduzir a cadência
	local isLate = now - nextShotTime > MAX_CATCH_UP
	nextShotTime = (if isLate then now else nextShotTime) + SHOT_INTERVAL

	WeaponServiceClient.fire(camera.CFrame.Position, camera.CFrame.LookVector)
	viewModel:recoil()
end

local function update(deltaTime: number)
	local life = currentLife
	if not life then
		return
	end

	if triggerInput then
		tryFire(life)
	end

	local motion = life.tracker:update(deltaTime)
	viewModel:update(deltaTime, motion)
	life.cameraSway:update(deltaTime, motion)
end

local function pressTrigger(input: InputObject)
	if currentLife and not isStowed then
		triggerInput = input
		-- Um novo aperto não herda o horário antigo, senão o segundo tiro sai cedo demais
		nextShotTime = math.max(nextShotTime, os.clock())
	end
end

local function requestReload()
	if not isStowed then
		WeaponServiceClient.reload()
	end
end

local function releaseTrigger(input: InputObject)
	local pressed = triggerInput
	if not pressed then
		return
	end

	local isMouseRelease = input.UserInputType == Enum.UserInputType.MouseButton1
		and pressed.UserInputType == Enum.UserInputType.MouseButton1

	if input == pressed or isMouseRelease then
		triggerInput = nil
	end
end

UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		pressTrigger(input)
	elseif input.KeyCode == Enum.KeyCode.R then
		requestReload()
	end
end)

-- Sem filtrar isGameProcessed: o dedo pode ser solto sobre qualquer elemento
UserInputService.InputEnded:Connect(releaseTrigger)
UserInputService.WindowFocusReleased:Connect(function()
	triggerInput = nil
end)

hud:onFirePressed(pressTrigger)
hud:onReloadPressed(requestReload)

WeaponServiceClient.onAmmoChanged(function(newAmmo, newIsReloading)
	ammo = newAmmo
	isReloading = newIsReloading
	hud:setAmmo(newAmmo, newIsReloading)
end)
WeaponServiceClient.onHitConfirmed(function()
	hud:showHit()
end)

-- Depois da câmera, para o tiro e a arma usarem a visão do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
