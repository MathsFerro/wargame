--!strict
-- Regra da pistola: munição, recarga e cadência de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local Magazine = require(script.Parent.Magazine)
local PickaxeConfig = require(ReplicatedStorage.Shared.PickaxeConfig)
local ShotResolver = require(script.Parent.ShotResolver)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local SHOT_INTERVAL = 1 / WeaponConfig.FireRate

export type Response = { Success: boolean, Message: string }
export type FireResponse = { Success: boolean, Message: string, HasHit: boolean }
export type AmmoObserver = (player: Player, ammo: number, isReloading: boolean) -> ()

type PlayerState = {
	magazine: Magazine.Magazine,
	nextShotTime: number,
	characterConnection: RBXScriptConnection?,
	diedConnection: RBXScriptConnection?,
}

local states: { [Player]: PlayerState } = {}
local ammoObserver: AmmoObserver? = nil

local WeaponService = {}

-- Com a picareta na mão, a pistola fica guardada
local function isStowed(character: Model): boolean
	return character:FindFirstChild(PickaxeConfig.ToolName) ~= nil
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	if state.diedConnection then
		state.diedConnection:Disconnect()
		state.diedConnection = nil
	end

	state.magazine:refill()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	state.diedConnection = humanoid.Died:Connect(function()
		state.magazine:cancelReload()
	end)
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
	local state: PlayerState = { magazine = magazine, nextShotTime = 0 }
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
	if state.diedConnection then
		state.diedConnection:Disconnect()
	end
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
