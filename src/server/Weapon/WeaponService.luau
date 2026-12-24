--!strict
-- Regra da pistola: munição, recarga e cadência de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local Magazine = require(script.Parent.Magazine)
local ShotResolver = require(script.Parent.ShotResolver)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local SHOT_INTERVAL = 1 / WeaponConfig.FireRate
local MINIMUM_DRAW_AGE = WeaponConfig.DrawDuration - WeaponConfig.DrawTolerance

export type Response = { Success: boolean, Message: string }
export type FireResponse = { Success: boolean, Message: string, HasHit: boolean }
export type AmmoObserver = (player: Player, ammo: number, isReloading: boolean) -> ()

type PlayerState = {
	magazine: Magazine.Magazine,
	nextShotTime: number,
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
}

local states: { [Player]: PlayerState } = {}
local ammoObserver: AmmoObserver? = nil

local WeaponService = {}

-- Com a pá na mão, a pistola fica guardada
local function isStowed(character: Model): boolean
	return character:FindFirstChild(ShovelConfig.ToolName) ~= nil
end

local function disconnectLife(state: PlayerState)
	for _, connection in state.lifeConnections do
		connection:Disconnect()
	end
	table.clear(state.lifeConnections)
end

-- Guardar a pistola cancela a recarga. Se o pente ficou vazio, ela recomeça no saque
local function watchStowing(state: PlayerState, character: Model, humanoid: Humanoid)
	local function onChildAdded(child: Instance)
		if child.Name == ShovelConfig.ToolName then
			state.magazine:cancelReload()
		end
	end

	local function onChildRemoved(child: Instance)
		if child.Name ~= ShovelConfig.ToolName or humanoid.Health <= 0 then
			return
		end

		local ammo = state.magazine:getState()
		if ammo == 0 then
			state.magazine:reload()
		end
	end

	table.insert(state.lifeConnections, character.ChildAdded:Connect(onChildAdded))
	table.insert(state.lifeConnections, character.ChildRemoved:Connect(onChildRemoved))
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectLife(state)
	state.magazine:refill()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	local diedConnection = humanoid.Died:Connect(function()
		state.magazine:cancelReload()
	end)
	table.insert(state.lifeConnections, diedConnection)
	watchStowing(state, character, humanoid)
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local magazine = Magazine.new(
		WeaponConfig.MagazineSize,
		WeaponConfig.ReloadDuration,
		function(ammo, isReloading)
			if ammoObserver then
				ammoObserver(player, ammo, isReloading)
			end
		end
	)
	local state: PlayerState = { magazine = magazine, nextShotTime = 0, lifeConnections = {} }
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
	state.magazine:Destroy()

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
		observer(player, state.magazine:getState())
	end
end

local function rejectShot(message: string): FireResponse
	return { Success = false, Message = message, HasHit = false }
end

-- origin e direction já chegam com tipo e valores validados pelo controller
function WeaponService.fire(player: Player, origin: Vector3, direction: Vector3): FireResponse
	local state = states[player]
	local character, head = CharacterModule.findAlive(player)
	if not state or not character or not head or isStowed(character) then
		return rejectShot("You can't shoot right now")
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return rejectShot("Still drawing your weapon")
	end

	if not state.magazine:canFire() then
		return rejectShot("No ammo loaded")
	end

	local now = os.clock()
	if now < state.nextShotTime - WeaponConfig.FireRateTolerance then
		return rejectShot("Shooting too fast")
	end

	if
		(origin - head.Position).Magnitude > WeaponConfig.MaxOriginDistance
		or not ShotResolver.isPathClear(character, head.Position, origin)
	then
		return rejectShot("Invalid shot origin")
	end

	-- Somar ao horário previsto impede que a tolerância aumente a cadência média
	state.nextShotTime = math.max(state.nextShotTime, now) + SHOT_INTERVAL
	state.magazine:consume()
	TeamService.endSpawnProtection(character)

	local hasHit, eliminatedCharacter = ShotResolver.resolve(player, character, origin, direction)
	if eliminatedCharacter then
		KillFeedService.reportKill(player, eliminatedCharacter, WeaponConfig.Id)
		DeathCamService.reportElimination(player, eliminatedCharacter)
	end

	return { Success = true, Message = "Shot fired", HasHit = hasHit }
end

function WeaponService.reload(player: Player): Response
	local state = states[player]
	local character = CharacterModule.findAlive(player)
	if not state or not character or isStowed(character) then
		return { Success = false, Message = "You can't reload right now" }
	end

	if not state.magazine:reload() then
		return { Success = false, Message = "Reload not needed" }
	end

	return { Success = true, Message = "Reloading" }
end

return table.freeze(WeaponService)
