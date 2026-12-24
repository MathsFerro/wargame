--!strict
-- Regra das armas: munição, recarga e cadência de cada arma de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local Magazine = require(script.Parent.Magazine)
local ShotResolver = require(script.Parent.ShotResolver)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }
export type FireResponse = { Success: boolean, Message: string, HasHit: boolean }
export type AmmoObserver = (
	player: Player,
	weaponId: string,
	ammo: number,
	isReloading: boolean
) -> ()
export type ReloadObserver = (player: Player, weaponId: string) -> ()

type WeaponState = {
	magazine: Magazine.Magazine,
	nextShotTime: number,
}

type PlayerState = {
	weapons: { [string]: WeaponState },
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
}

local states: { [Player]: PlayerState } = {}
local ammoObserver: AmmoObserver? = nil
local reloadObservers: { ReloadObserver } = {}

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

-- Guardar uma arma cancela a recarga dela. Se o pente ficou vazio, ela recomeça no saque
local function refreshReloads(state: PlayerState, character: Model)
	local heldWeapon = findUsableWeapon(character)

	for weaponId, weaponState in state.weapons do
		if not heldWeapon or heldWeapon.Id ~= weaponId then
			weaponState.magazine:cancelReload()
		elseif weaponState.magazine:getState() == 0 then
			weaponState.magazine:reload()
		end
	end
end

local function watchStowing(state: PlayerState, character: Model, humanoid: Humanoid)
	local function onChildChanged(child: Instance)
		if child:IsA("Tool") and humanoid.Health > 0 then
			refreshReloads(state, character)
		end
	end

	table.insert(state.lifeConnections, character.ChildAdded:Connect(onChildChanged))
	table.insert(state.lifeConnections, character.ChildRemoved:Connect(onChildChanged))
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectLife(state)
	for _, weaponState in state.weapons do
		weaponState.magazine:refill()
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
	local magazine = Magazine.new(
		weapon.MagazineSize,
		weapon.ReloadDuration,
		function(ammo, isReloading)
			if ammoObserver then
				ammoObserver(player, weapon.Id, ammo, isReloading)
			end
			if isReloading and not wasReloading then
				for _, observer in reloadObservers do
					observer(player, weapon.Id)
				end
			end
			wasReloading = isReloading
		end
	)

	return { magazine = magazine, nextShotTime = 0 }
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

local function rejectShot(message: string): FireResponse
	return { Success = false, Message = message, HasHit = false }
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
	then
		return rejectShot("Invalid shot origin")
	end

	-- Somar ao horário previsto impede que a tolerância aumente a cadência média
	weaponState.nextShotTime = math.max(weaponState.nextShotTime, now) + 1 / weapon.FireRate
	weaponState.magazine:consume()
	TeamService.endSpawnProtection(character)

	local hasHit, eliminatedCharacter = ShotResolver.resolve({
		shooter = player,
		shooterCharacter = character,
		weapon = weapon,
		origin = origin,
		direction = direction,
	})
	if eliminatedCharacter then
		KillFeedService.reportKill(player, eliminatedCharacter, weapon.Id)
		DeathCamService.reportElimination(player, eliminatedCharacter)
	end

	return { Success = true, Message = "Shot fired", HasHit = hasHit }
end

function WeaponService.reload(player: Player): Response
	local character = CharacterModule.findAlive(player)
	if not character then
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

return table.freeze(WeaponService)
