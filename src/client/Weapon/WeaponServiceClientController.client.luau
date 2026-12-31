--!strict
-- Entrada da arma no client: gatilho, recarga, mira e HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimAssistConfig = require(ReplicatedStorage.Shared.AimAssistConfig)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local AutoFire = require(script.Parent.Parent.AimAssist.AutoFire)
local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local Crosshair = require(script.Parent.Crosshair)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local ReloadState = require(script.Parent.ReloadState)
local ShotEffects = require(script.Parent.Parent.ShotEffects.ShotEffects)
local ShotPrediction = require(script.Parent.Parent.ShotEffects.ShotPrediction)
local SpreadModule = require(ReplicatedStorage.Shared.Modules.SpreadModule)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local StanceModule = require(ReplicatedStorage.Shared.Modules.StanceModule)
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

-- reloadStartedAt, em os.clock(), só existe durante a recarga
type AmmoState = { ammo: number, isReloading: boolean, reloadStartedAt: number? }

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local hud = WeaponHud.new(playerGui)
-- O primeiro personagem demora a nascer, porque o server define o time antes
hud:setAlive(false)
-- Já nasce escondida
local crosshair = Crosshair.new(playerGui)

local currentLife: Life? = nil
local triggerInput: InputObject? = nil
local nextShotTime = 0
local lastShotAt = 0
-- O aperto atual do gatilho veio durante uma recarga por bala, com bala no pente
local isInterruptingReload = false
-- A arma está atirando sozinha, ou esperando a cadência com o inimigo ainda na mira
local isAutoFiring = false
-- Recarga pedida e ainda sem resposta do server: até lá, o tiro automático a interromperia
local reloadResponseDeadline = 0
-- nil com as mãos vazias ou com uma ferramenta que não é arma
local heldWeapon: WeaponConfig.Weapon? = nil
-- Cópia do estado do server por arma, usada para a recarga e para não pedir tiro sem bala
local ammoStates: { [string]: AmmoState } = {}
-- Cópia da rajada da arma na mão, só para desenhar a mira: quem desvia o tiro é o server
local bloom: SpreadModule.Bloom = SpreadModule.NO_BLOOM

-- O gatilho segurado segura a corrida do analógico
local function setTrigger(input: InputObject?)
	triggerInput = input
	SprintState.setActionHeld("Weapon", input ~= nil)
end

-- Conta como o gatilho segurado: sem isso, o jogador correria entre um tiro e outro
local function setAutoFiring(value: boolean)
	if value ~= isAutoFiring then
		isAutoFiring = value
		SprintState.setActionHeld("AutoFire", value)
	end
end

-- Zera também a espera antes do primeiro tiro
local function stopAutoFire()
	AutoFire.reset()
	setAutoFiring(false)
end

local function endLife()
	setTrigger(nil)
	stopAutoFire()
	heldWeapon = nil
	ReloadState.setReloading(false)
	hud:setAlive(false)
	crosshair:setAlive(false)
	hud:setReloadProgress(nil)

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

local function syncReloadState(weapon: WeaponConfig.Weapon)
	local state = getAmmoState(weapon)
	ReloadState.setReloading(state.isReloading)
end

local function refreshHeldWeapon(character: Model)
	heldWeapon = HeldItemModule.findWeapon(character)
	isInterruptingReload = false
	reloadResponseDeadline = 0
	stopAutoFire()
	hud:setStowed(heldWeapon == nil)
	-- Trocar de item zera a rajada, como no server
	bloom = SpreadModule.NO_BLOOM

	if not heldWeapon then
		ReloadState.setReloading(false)
		return
	end

	syncReloadState(heldWeapon)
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
			setTrigger(nil)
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
	crosshair:setAlive(true)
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

	return state.ammo > 0 and (not state.isReloading or isInterruptingReload)
end

-- O tiro interrompe a recarga sem esperar o server, que faz o mesmo ao recebê-lo
local function stopLocalReload(weapon: WeaponConfig.Weapon)
	isInterruptingReload = false
	local state = ammoStates[weapon.Id]
	if not state or not state.isReloading then
		return
	end

	state.isReloading = false
	state.reloadStartedAt = nil
	ReloadState.setReloading(false)
	ViewModelHands.setReload(nil)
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

	lastShotAt = now
	WeaponServiceClient.fire(origin, direction)
	stopLocalReload(weapon)
	bloom = SpreadModule.addShot(weapon, bloom, now)
	SprintState.interrupt()
	ViewModelHands.recoil()
	WeaponSounds.play(life.character, weapon.Id, "Shoot")
	ShotEffects.playOwnFlash(weapon.Id)
	ShotPrediction.play({
		character = life.character,
		weapon = weapon,
		origin = origin,
		direction = direction,
	})
	crosshair:kick()
end

-- O gatilho manual tem prioridade, e a recarga nunca é interrompida nem recomeçada
local function canAutoFire(life: Life, weapon: WeaponConfig.Weapon): boolean
	local state = getAmmoState(weapon)

	return not triggerInput
		and life.humanoid.Health > 0
		and state.ammo > 0
		and not state.isReloading
		and os.clock() >= reloadResponseDeadline
		and AutoFire.canUse(life.character, weapon)
end

local function updateAutoFire(life: Life, weapon: WeaponConfig.Weapon)
	local camera = workspace.CurrentCamera
	if not camera or not canAutoFire(life, weapon) then
		stopAutoFire()
		return
	end

	local origin, direction = getShot(camera, life.character, weapon.Range)
	if not origin or not direction then
		stopAutoFire()
		return
	end

	local isOnTarget = AutoFire.update({
		character = life.character,
		weapon = weapon,
		origin = origin,
		direction = direction,
	})
	local now = os.clock()
	-- No saque o jogador continua correndo: a rajada só começa quando o tiro pode sair
	if not isOnTarget or (not isAutoFiring and now < nextShotTime) then
		setAutoFiring(false)
		return
	end

	if not isAutoFiring then
		setAutoFiring(true)
		-- Como em um novo aperto do gatilho, para o segundo tiro não sair cedo demais
		nextShotTime = math.max(nextShotTime, now)
	end
	tryFire(life, weapon)
end

-- nil sem tracinhos para desenhar: sem arma, mirando ou correndo, quando nem vale ler o chão
local function findSpreadAngle(character: Model): number?
	local weapon = heldWeapon
	if not weapon or AimDownSightsState.isAiming() or SprintState.isSprinting() then
		return nil
	end

	local bloomAngle = SpreadModule.getBloomAngle(weapon, bloom, os.clock())
	local stance = StanceModule.read(character, false)

	return SpreadModule.getAngle(weapon, bloomAngle, stance)
end

local function updateCrosshair(character: Model, deltaTime: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	crosshair:update(deltaTime, {
		isArmed = heldWeapon ~= nil,
		isSprinting = SprintState.isSprinting(),
		spreadAngle = findSpreadAngle(character),
		fieldOfView = camera.FieldOfView,
	})
end

-- nil sem recarga na arma da mão
local function findReloadProgress(): number?
	local weapon = heldWeapon
	if not weapon then
		return nil
	end

	local startedAt = getAmmoState(weapon).reloadStartedAt
	if not startedAt then
		return nil
	end

	return (os.clock() - startedAt) / weapon.ReloadDuration
end

-- Escondido sem arma na mão, antes de o server informar o pente, na recarga (a barra de recarga
-- toma o lugar) e correndo, quando a mira some
local function updateAmmo()
	local weapon = heldWeapon
	if not weapon then
		hud:setAmmo(nil, 0)
		return
	end

	local state = ammoStates[weapon.Id]
	local isShown = state ~= nil and not state.isReloading and not SprintState.isSprinting()
	local ammo = if isShown then state.ammo else nil
	hud:setAmmo(ammo, weapon.MagazineSize)
end

local function update(deltaTime: number)
	local life = currentLife
	if not life then
		return
	end

	hud:setReloadProgress(findReloadProgress())
	if heldWeapon and triggerInput then
		tryFire(life, heldWeapon)
	end
	if heldWeapon then
		updateAutoFire(life, heldWeapon)
	end
	updateCrosshair(life.character, deltaTime)
	updateAmmo()
end

local function requestReload()
	local weapon = heldWeapon
	if not currentLife or not weapon or ActionLock.isLocked() then
		return
	end

	local state = getAmmoState(weapon)
	if state.isReloading or state.ammo >= weapon.MagazineSize then
		return
	end

	-- A corrida para já no pedido, sem esperar a resposta do server
	SprintState.interrupt()
	reloadResponseDeadline = os.clock() + AimAssistConfig.AutoFire.ReloadResponseTimeout
	WeaponServiceClient.reload()
end

local function pressTrigger(input: InputObject)
	if not currentLife or not heldWeapon or ActionLock.isLocked() then
		return
	end

	setTrigger(input)
	-- Um novo aperto não herda o horário antigo, senão o segundo tiro sai cedo demais
	nextShotTime = math.max(nextShotTime, os.clock())
	-- Só um novo aperto interrompe: o gatilho já segurado espera a recarga acabar
	local state = getAmmoState(heldWeapon)
	isInterruptingReload = heldWeapon.ReloadsPerShell == true
		and state.isReloading
		and state.ammo > 0
	-- Pente vazio sem recarga só acontece depois de um cancelamento: o gatilho a recomeça
	if getAmmoState(heldWeapon).ammo == 0 then
		requestReload()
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
		setTrigger(nil)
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
	setTrigger(nil)
end)
ActionLock.onLocked(function()
	setTrigger(nil)
end)

hud:onFirePressed(pressTrigger)
hud:onReloadPressed(requestReload)
hud:onAimPressed(AimDownSightsState.requestToggle)
AimDownSightsState.onChanged(function()
	hud:setAiming(AimDownSightsState.isAiming())
end)

WeaponServiceClient.onAmmoChanged(function(weaponId, ammo, isReloading)
	local previous = ammoStates[weaponId]
	local wasReloading = previous ~= nil and previous.isReloading
	-- Na recarga por bala, cada uma que entra recomeça a barra e a animação
	local isNewCycle = isReloading and (not wasReloading or ammo > (previous :: AmmoState).ammo)
	local reloadStartedAt: number? = nil
	if isNewCycle then
		reloadStartedAt = os.clock()
	elseif isReloading and previous then
		reloadStartedAt = previous.reloadStartedAt
	end
	ammoStates[weaponId] =
		{ ammo = ammo, isReloading = isReloading, reloadStartedAt = reloadStartedAt }

	local weapon = heldWeapon
	if not weapon or weapon.Id ~= weaponId then
		return
	end

	if isReloading then
		reloadResponseDeadline = 0
	end
	if isNewCycle then
		ViewModelHands.setReload(weapon.ReloadDuration)
		-- Cobre a recarga automática, que o client não pede
		if not wasReloading then
			SprintState.interrupt()
		end
	elseif wasReloading and not isReloading then
		ViewModelHands.setReload(nil)
	end
	syncReloadState(weapon)
end)
WeaponServiceClient.onHitConfirmed(function(hit)
	if hit.IsSilent then
		return
	end

	hud:showHit(hit.IsHeadshot, hit.IsElimination, hit.IsShielded or hit.HasBrokenShield)
	WeaponSounds.playHit(lastShotAt, hit)
end)
WeaponServiceClient.onEliminationConfirmed(function(victimName, isHeadshot)
	hud:showKill(victimName, isHeadshot)
end)
WeaponServiceClient.onAssistConfirmed(function(victimName)
	hud:showAssist(victimName)
end)

WeaponServiceClient.onSupportXpGained(function(source, xp)
	hud:showSupport(source, xp)
end)

-- Depois da câmera, para o tiro usar a visão do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
