--!strict
-- Entrada da arma no client: gatilho, recarga e HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponAim = require(script.Parent.WeaponAim)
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
	character: Model,
	humanoid: Humanoid,
	diedConnection: RBXScriptConnection,
	toolConnections: { RBXScriptConnection },
}

local player = Players.LocalPlayer
-- A mira própria substitui o cursor
UserInputService.MouseIconEnabled = false

local hud = WeaponHud.new(player:WaitForChild("PlayerGui"))
-- O primeiro personagem demora a nascer, porque o server define o time antes
hud:setAlive(false)

local currentLife: Life? = nil
local triggerInput: InputObject? = nil
local nextShotTime = 0
-- Guardada enquanto a pá está na mão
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
end

local function refreshStowed(character: Model)
	isStowed = character:FindFirstChild(ShovelConfig.ToolName) ~= nil
	hud:setStowed(isStowed)

	if isStowed then
		triggerInput = nil
		return
	end

	-- Saque: segurando o gatilho, o primeiro tiro sai quando ele termina
	nextShotTime = math.max(nextShotTime, os.clock() + WeaponConfig.DrawDuration)
end

local function watchStowed(character: Model): { RBXScriptConnection }
	local function onChildChanged(child: Instance)
		if child.Name == ShovelConfig.ToolName then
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
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	hud:setAlive(true)
	refreshStowed(character)
	currentLife = {
		character = character,
		humanoid = humanoid,
		diedConnection = humanoid.Died:Connect(endLife),
		toolConnections = watchStowed(character),
	}
end

-- Na 1ª pessoa a câmera está na cabeça, e o tiro sai dela
local function getShot(camera: Camera, character: Model): (Vector3?, Vector3?)
	if CameraMode.isThirdPerson() then
		return WeaponAim.fromHead(camera, character)
	end

	return camera.CFrame.Position, camera.CFrame.LookVector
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

	local origin, direction = getShot(camera, life.character)
	if not origin or not direction then
		return
	end

	-- Soma ao horário previsto para o arredondamento dos frames não reduzir a cadência
	local isLate = now - nextShotTime > MAX_CATCH_UP
	nextShotTime = (if isLate then now else nextShotTime) + SHOT_INTERVAL

	WeaponServiceClient.fire(origin, direction)
	ViewModelHands.recoil()
end

local function update()
	if currentLife and triggerInput then
		tryFire(currentLife)
	end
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
	if newIsReloading ~= isReloading then
		ViewModelHands.setReload(if newIsReloading then WeaponConfig.ReloadDuration else nil)
	end
	isReloading = newIsReloading
	hud:setAmmo(newAmmo, newIsReloading)
end)
WeaponServiceClient.onHitConfirmed(function()
	hud:showHit()
end)

-- Depois da câmera, para o tiro usar a visão do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
