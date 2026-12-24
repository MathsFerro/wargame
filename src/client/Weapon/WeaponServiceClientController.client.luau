--!strict
-- Entrada da arma no client: gatilho, recarga e HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponAim = require(script.Parent.WeaponAim)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponHud = require(script.Parent.WeaponHud)
local WeaponServiceClient = require(script.Parent.WeaponServiceClient)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)

-- Atraso que o próximo tiro pode compensar. Usa só metade da tolerância do server,
-- e a outra metade fica para a variação de rede
local MAX_CATCH_UP = WeaponConfig.Server.FireRateTolerance / 2
local RENDER_STEP_NAME = "Weapon"

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	humanoid: Humanoid,
	diedConnection: RBXScriptConnection,
	toolConnections: { RBXScriptConnection },
}

type AmmoState = { ammo: number, isReloading: boolean }

local player = Players.LocalPlayer
local hud = WeaponHud.new(player:WaitForChild("PlayerGui"))
-- O primeiro personagem demora a nascer, porque o server define o time antes
hud:setAlive(false)

local currentLife: Life? = nil
local triggerInput: InputObject? = nil
local nextShotTime = 0
-- nil com as mãos vazias ou com uma ferramenta que não é arma
local heldWeapon: WeaponConfig.Weapon? = nil
-- Cópia do estado do server por arma, usada para o contador e para não pedir tiro sem bala
local ammoStates: { [string]: AmmoState } = {}

local function endLife()
	triggerInput = nil
	heldWeapon = nil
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

local function getAmmoState(weapon: WeaponConfig.Weapon): AmmoState
	return ammoStates[weapon.Id] or { ammo = 0, isReloading = false }
end

local function showAmmo(weapon: WeaponConfig.Weapon)
	local state = getAmmoState(weapon)
	hud:setAmmo(state.ammo, weapon.MagazineSize, state.isReloading)
end

local function refreshHeldWeapon(character: Model)
	heldWeapon = HeldItemModule.findWeapon(character)
	hud:setStowed(heldWeapon == nil)

	if not heldWeapon then
		return
	end

	showAmmo(heldWeapon)
	-- Saque: segurando o gatilho, o primeiro tiro sai quando ele termina
	nextShotTime = math.max(nextShotTime, os.clock() + heldWeapon.DrawDuration)
end

local function watchHeldWeapon(character: Model): { RBXScriptConnection }
	local function onChildAdded(child: Instance)
		if not child:IsA("Tool") then
			return
		end

		refreshHeldWeapon(character)
		-- Só uma ferramenta solta o gatilho; na troca entre armas ele continua apertado
		if not heldWeapon then
			triggerInput = nil
		end
	end

	local function onChildRemoved(child: Instance)
		if child:IsA("Tool") then
			refreshHeldWeapon(character)
		end
	end

	return {
		character.ChildAdded:Connect(onChildAdded),
		character.ChildRemoved:Connect(onChildRemoved),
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
	refreshHeldWeapon(character)
	currentLife = {
		character = character,
		humanoid = humanoid,
		diedConnection = humanoid.Died:Connect(endLife),
		toolConnections = watchHeldWeapon(character),
	}
end

-- Na 1ª pessoa a câmera está na cabeça, e o tiro sai dela
local function getShot(camera: Camera, character: Model, range: number): (Vector3?, Vector3?)
	if CameraMode.isThirdPerson() then
		return WeaponAim.fromHead(camera, character, range)
	end

	return camera.CFrame.Position, camera.CFrame.LookVector
end

local function canShoot(weapon: WeaponConfig.Weapon): boolean
	local state = getAmmoState(weapon)

	return not state.isReloading and state.ammo > 0
end

local function tryFire(life: Life, weapon: WeaponConfig.Weapon)
	local camera = workspace.CurrentCamera
	local now = os.clock()
	if not camera or now < nextShotTime or not canShoot(weapon) then
		return
	end

	if life.humanoid.Health <= 0 then
		return
	end

	local origin, direction = getShot(camera, life.character, weapon.Range)
	if not origin or not direction then
		return
	end

	-- Soma ao horário previsto para o arredondamento dos frames não reduzir a cadência
	local isLate = now - nextShotTime > MAX_CATCH_UP
	nextShotTime = (if isLate then now else nextShotTime) + 1 / weapon.FireRate

	WeaponServiceClient.fire(origin, direction)
	ViewModelHands.recoil()
	WeaponSounds.play(life.character, weapon.Id, "Shoot")
end

local function update()
	if currentLife and heldWeapon and triggerInput then
		tryFire(currentLife, heldWeapon)
	end
end

local function pressTrigger(input: InputObject)
	if currentLife and heldWeapon then
		triggerInput = input
		-- Um novo aperto não herda o horário antigo, senão o segundo tiro sai cedo demais
		nextShotTime = math.max(nextShotTime, os.clock())
	end
end

local function requestReload()
	if heldWeapon then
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
hud:onAimPressed(AimDownSightsState.requestToggle)
AimDownSightsState.onChanged(function()
	hud:setAiming(AimDownSightsState.isAiming())
end)

WeaponServiceClient.onAmmoChanged(function(weaponId, ammo, isReloading)
	local previous = ammoStates[weaponId]
	ammoStates[weaponId] = { ammo = ammo, isReloading = isReloading }

	local weapon = heldWeapon
	if not weapon or weapon.Id ~= weaponId then
		return
	end

	local wasReloading = previous ~= nil and previous.isReloading
	if isReloading ~= wasReloading then
		ViewModelHands.setReload(if isReloading then weapon.ReloadDuration else nil)
	end
	showAmmo(weapon)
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
