--!strict
-- Regra das armas: munição, recarga, cadência e precisão de cada arma de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local Magazine = require(script.Parent.Magazine)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotResolver = require(script.Parent.ShotResolver)
local ShotScheduleModule = require(ReplicatedStorage.Shared.Modules.ShotScheduleModule)
local SpreadModule = require(ReplicatedStorage.Shared.Modules.SpreadModule)
local StanceModule = require(ReplicatedStorage.Shared.Modules.StanceModule)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }
-- O que o client precisa para desenhar o tiro
export type Trace = {
	WeaponId: string,
	Impacts: { ShotEffectConfig.ShotImpact },
}
export type FireResponse = {
	Success: boolean,
	Message: string,
	Hits: { CombatFeedbackService.Hit }?,
	Trace: Trace?,
}
export type AmmoObserver = (
	player: Player,
	weaponId: string,
	ammo: number,
	isReloading: boolean
) -> ()
export type ReloadObserver = (player: Player, weaponId: string) -> ()
export type ShotObserver = (player: Player) -> ()
export type AimQuery = (player: Player) -> boolean
export type SpinQuery = (player: Player) -> boolean

type WeaponState = {
	magazine: Magazine.Magazine,
	nextShotTime: number,
	shotTimes: { number }, -- os últimos tiros da arma de rajada (ver ShotScheduleModule)
	bloom: SpreadModule.Bloom,
}

type PlayerState = {
	weapons: { [string]: WeaponState },
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
}

local states: { [Player]: PlayerState } = {}
local ammoObserver: AmmoObserver? = nil
local reloadObservers: { ReloadObserver } = {}
local reloadCycleObservers: { ReloadObserver } = {}
local reloadInterruptObservers: { ReloadObserver } = {}
local shotObservers: { ShotObserver } = {}
-- A mira pela arma depende deste service, e por isso é ela que registra a consulta
local aimQuery: AimQuery? = nil
-- O giro dos canos também a registra, pelo mesmo motivo
local spinQuery: SpinQuery? = nil
local spreadRandom = Random.new()

local WeaponService = {}

local function disconnectLife(state: PlayerState)
	for _, connection in state.lifeConnections do
		connection:Disconnect()
	end
	table.clear(state.lifeConnections)
end

local function cancelReloads(state: PlayerState)
	for _, weaponState in state.weapons do
		weaponState.magazine:cancelReload()
	end
end

-- Com várias ferramentas no personagem, nenhuma arma está em uso
local function findUsableWeapon(character: Model): WeaponConfig.Weapon?
	if CharacterModule.hasSeveralTools(character) then
		return nil
	end

	return HeldItemModule.findWeapon(character)
end

WeaponService.findUsableWeapon = findUsableWeapon

-- Em uma escada não se recarrega. Lido do atributo: o LadderService depende deste service
local function isOnLadder(character: Model): boolean
	return character:GetAttribute(LadderConfig.CharacterAttribute) == true
end

-- Guardar uma arma cancela a recarga e zera a rajada dela. Se o pente ficou vazio, a recarga
-- recomeça no saque
local function refreshWeapons(state: PlayerState, character: Model)
	local heldWeapon = findUsableWeapon(character)

	for weaponId, weaponState in state.weapons do
		if not heldWeapon or heldWeapon.Id ~= weaponId then
			weaponState.magazine:cancelReload()
			weaponState.bloom = SpreadModule.NO_BLOOM
		elseif weaponState.magazine:getState() == 0 and not isOnLadder(character) then
			weaponState.magazine:reload()
		end
	end
end

local function watchStowing(state: PlayerState, character: Model, humanoid: Humanoid)
	local function onChildChanged(child: Instance)
		if child:IsA("Tool") and humanoid.Health > 0 then
			refreshWeapons(state, character)
		end
	end

	table.insert(state.lifeConnections, character.ChildAdded:Connect(onChildChanged))
	table.insert(state.lifeConnections, character.ChildRemoved:Connect(onChildChanged))
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectLife(state)
	for _, weaponState in state.weapons do
		weaponState.magazine:refill()
		weaponState.bloom = SpreadModule.NO_BLOOM
	end

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	local diedConnection = humanoid.Died:Connect(function()
		cancelReloads(state)
	end)
	table.insert(state.lifeConnections, diedConnection)
	watchStowing(state, character, humanoid)
end

local function createWeaponState(player: Player, weapon: WeaponConfig.Weapon): WeaponState
	local wasReloading = false
	local lastAmmo = 0
	local magazine = Magazine.new(
		weapon.MagazineSize,
		weapon.ReloadDuration,
		weapon.ReloadsPerShell == true,
		function(ammo, isReloading)
			if ammoObserver then
				ammoObserver(player, weapon.Id, ammo, isReloading)
			end
			if isReloading and not wasReloading then
				for _, observer in reloadObservers do
					observer(player, weapon.Id)
				end
			end
			if isReloading and (not wasReloading or ammo > lastAmmo) then
				for _, observer in reloadCycleObservers do
					observer(player, weapon.Id)
				end
			end
			wasReloading = isReloading
			lastAmmo = ammo
		end
	)

	return {
		magazine = magazine,
		nextShotTime = 0,
		shotTimes = {},
		bloom = SpreadModule.NO_BLOOM,
	}
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { weapons = {}, lifeConnections = {} }
	for weaponId, weapon in WeaponConfig.Weapons do
		state.weapons[weaponId] = createWeaponState(player, weapon)
	end
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)

	if player.Character then
		task.spawn(onCharacterAdded, player, state, player.Character)
	end
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	for _, weaponState in state.weapons do
		weaponState.magazine:Destroy()
	end

	if state.characterConnection then
		state.characterConnection:Disconnect()
	end
	disconnectLife(state)
end

function WeaponService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

-- Também informa o estado de quem já entrou, para não depender da ordem dos scripts
function WeaponService.observeAmmo(observer: AmmoObserver)
	ammoObserver = observer

	for player, state in states do
		for weaponId, weaponState in state.weapons do
			observer(player, weaponId, weaponState.magazine:getState())
		end
	end
end

-- Avisa o começo de cada recarga, pedida ou automática
function WeaponService.observeReloadStart(observer: ReloadObserver)
	table.insert(reloadObservers, observer)
end

-- Avisa o começo da recarga e, na recarga por bala, o de cada bala seguinte
function WeaponService.observeReloadCycle(observer: ReloadObserver)
	table.insert(reloadCycleObservers, observer)
end

-- Avisa o tiro que interrompeu uma recarga, antes da recarga automática que ele possa começar
function WeaponService.observeReloadInterrupt(observer: ReloadObserver)
	table.insert(reloadInterruptObservers, observer)
end

-- Avisa cada tiro aceito
function WeaponService.observeShot(observer: ShotObserver)
	table.insert(shotObservers, observer)
end

-- Sem consulta registrada, ninguém conta como mirando
function WeaponService.setAimQuery(query: AimQuery)
	aimQuery = query
end

-- Diz se os canos da arma na mão já giraram o bastante. Sem consulta registrada, a arma que gira
-- não atira
function WeaponService.setSpinQuery(query: SpinQuery)
	spinQuery = query
end

-- Retorna o desvio deste tiro e já soma o próprio tiro à rajada
local function takeSpreadAngle(
	weapon: WeaponConfig.Weapon,
	weaponState: WeaponState,
	stance: SpreadModule.Stance
): number
	local now = os.clock()
	local bloomAngle = SpreadModule.getBloomAngle(weapon, weaponState.bloom, now)
	weaponState.bloom = SpreadModule.addShot(weapon, weaponState.bloom, now)

	return SpreadModule.getAngle(weapon, bloomAngle, stance)
end

local function rejectShot(message: string): FireResponse
	return { Success = false, Message = message }
end

-- Retorna a arma na mão do personagem e o estado dela para este jogador
local function findHeldWeapon(
	player: Player,
	character: Model
): (WeaponConfig.Weapon?, WeaponState?)
	local state = states[player]
	local weapon = findUsableWeapon(character)
	if not state or not weapon then
		return nil, nil
	end

	return weapon, state.weapons[weapon.Id]
end

-- origin e direction já chegam com tipo e valores validados pelo controller
function WeaponService.fire(player: Player, origin: Vector3, direction: Vector3): FireResponse
	local character, head = CharacterModule.findAlive(player)
	if not character or not head then
		return rejectShot("You can't shoot right now")
	end

	local weapon, weaponState = findHeldWeapon(player, character)
	if not weapon or not weaponState then
		return rejectShot("You can't shoot right now")
	end

	local minimumDrawAge = weapon.DrawDuration - WeaponConfig.Server.DrawTolerance
	if not DrawService.isDrawn(player, character, minimumDrawAge) then
		return rejectShot("Still drawing your weapon")
	end

	if weapon.Spin and not (spinQuery and spinQuery(player)) then
		return rejectShot("Barrels still spinning up")
	end

	if not weaponState.magazine:canFire() then
		return rejectShot("No ammo loaded")
	end

	local now = os.clock()
	if now < weaponState.nextShotTime - WeaponConfig.Server.FireRateTolerance then
		return rejectShot("Shooting too fast")
	end

	if
		(origin - head.Position).Magnitude > WeaponConfig.Server.MaxOriginDistance
		or not ShotResolver.isPathClear(character, head.Position, origin)
		or not LeanSpaceModule.isHeadClear(character, head)
	then
		return rejectShot("Invalid shot origin")
	end

	-- Somar ao horário previsto impede que a tolerância aumente a cadência média
	local shotTime = math.max(weaponState.nextShotTime, now)
	weaponState.nextShotTime = ShotScheduleModule.addShot(weapon, weaponState.shotTimes, shotTime)
	-- Antes de gastar a bala: a última inicia a recarga automática, que desfaz a mira
	local isAiming = aimQuery ~= nil and aimQuery(player)
	local stance = StanceModule.read(character, isAiming)
	local spreadAngle = takeSpreadAngle(weapon, weaponState, stance)
	local _, isInterruptingReload = weaponState.magazine:getState()
	if isInterruptingReload then
		for _, observer in reloadInterruptObservers do
			observer(player, weapon.Id)
		end
	end
	weaponState.magazine:consume()
	CharacterDamageModule.endSpawnProtection(character)
	for _, observer in shotObservers do
		observer(player)
	end

	local result = ShotResolver.resolve({
		shooter = player,
		shooterCharacter = character,
		weapon = weapon,
		origin = origin,
		direction = SpreadModule.deflect(direction, spreadAngle, spreadRandom),
	})
	for _, hit in result.Hits do
		if hit.IsElimination then
			KillFeedService.reportKill(player, hit.Target, weapon.Id)
			StatsService.reportKill(player, hit.Target, weapon.Id, hit.IsHeadshot)
			DeathCamService.reportElimination(player, hit.Target)
		end
	end

	return {
		Success = true,
		Message = "Shot fired",
		Hits = result.Hits,
		Trace = { WeaponId = weapon.Id, Impacts = result.Impacts },
	}
end

-- Balas no pente de uma arma do jogador, esteja ela na mão ou não
function WeaponService.getAmmo(player: Player, weaponId: string): number?
	local state = states[player]
	local weaponState = if state then state.weapons[weaponId] else nil
	if not weaponState then
		return nil
	end

	local ammo = weaponState.magazine:getState()

	return ammo
end

-- Cancela a recarga e a rajada em andamento, como uma troca de item
function WeaponService.setAmmo(player: Player, weaponId: string, ammo: number)
	local state = states[player]
	local weaponState = if state then state.weapons[weaponId] else nil
	if not weaponState then
		return
	end

	weaponState.bloom = SpreadModule.NO_BLOOM
	weaponState.magazine:setAmmo(ammo)
end

function WeaponService.isReloading(player: Player): boolean
	local character = CharacterModule.findAlive(player)
	if not character then
		return false
	end

	local _, weaponState = findHeldWeapon(player, character)
	if not weaponState then
		return false
	end

	local _, isReloading = weaponState.magazine:getState()

	return isReloading
end

-- Retorna também a arma, para quem precisa interromper o som da recarga
function WeaponService.cancelReload(player: Player): (Response, string?)
	local character = CharacterModule.findAlive(player)
	if not character or not WeaponService.isReloading(player) then
		return { Success = false, Message = "Not reloading" }, nil
	end

	local weapon, weaponState = findHeldWeapon(player, character)
	if not weapon or not weaponState then
		return { Success = false, Message = "Not reloading" }, nil
	end

	weaponState.magazine:cancelReload()

	return { Success = true, Message = "Reload cancelled" }, weapon.Id
end

function WeaponService.reload(player: Player): Response
	local character = CharacterModule.findAlive(player)
	if not character or isOnLadder(character) then
		return { Success = false, Message = "You can't reload right now" }
	end

	local _, weaponState = findHeldWeapon(player, character)
	if not weaponState then
		return { Success = false, Message = "You can't reload right now" }
	end

	if not weaponState.magazine:reload() then
		return { Success = false, Message = "Reload not needed" }
	end

	return { Success = true, Message = "Reloading" }
end

-- Recomeça a recarga que não pôde acontecer com o pente vazio, como em um novo saque
function WeaponService.reloadIfEmpty(player: Player)
	local character = CharacterModule.findAlive(player)
	if not character then
		return
	end

	local _, weaponState = findHeldWeapon(player, character)
	if weaponState and weaponState.magazine:getState() == 0 then
		WeaponService.reload(player)
	end
end

return table.freeze(WeaponService)
