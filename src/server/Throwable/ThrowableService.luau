--!strict
-- Regra dos arremessáveis: unidades de cada vida, validação do arremesso, voo e hora de explodir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local ExplosionResolver = require(script.Parent.ExplosionResolver)
local SmokeCloudService = require(script.Parent.SmokeCloudService)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableTrajectoryModule =
	require(ReplicatedStorage.Shared.Modules.ThrowableTrajectoryModule)
local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

export type Response = { Success: boolean, Message: string }
export type CountObserver = (player: Player, throwableId: string, count: number) -> ()
export type FlightObserver = (flight: ThrowableConfig.Flight) -> ()
-- Fim de um voo. position nil: o arremessável sumiu sem explodir nem abrir
export type ExplosionObserver = (flightId: number, position: Vector3?, throwableId: string) -> ()
export type ThrowObserver = (player: Player) -> ()

-- O que o jogador carrega na vida atual
type Supply = { throwableId: string, count: number, nextThrowTime: number }

type Airborne = {
	thrower: Player,
	team: Team,
	throwable: ThrowableConfig.Throwable,
	state: ThrowableTrajectoryModule.State,
	thrownAt: number, -- os.clock()
	simulated: number, -- segundos de voo já calculados
}

local MINIMUM_DRAW_AGE = ThrowableConfig.DrawDuration - ThrowableConfig.Server.DrawTolerance
local TIME_STEP = ThrowableConfig.Flight.TimeStep

local templates: { [string]: Tool } = {}
local supplies: { [Player]: Supply } = {}
local airborne: { [number]: Airborne } = {}
local nextFlightId = 0
local countObserver: CountObserver? = nil
local flightObserver: FlightObserver? = nil
local explosionObserver: ExplosionObserver? = nil
local throwObservers: { ThrowObserver } = {}

local ThrowableService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function notifyCount(player: Player, supply: Supply)
	if countObserver then
		countObserver(player, supply.throwableId, supply.count)
	end
end

local function finish(flightId: number, position: Vector3?)
	local throwableId = airborne[flightId].throwable.Id
	airborne[flightId] = nil
	if explosionObserver then
		explosionObserver(flightId, position, throwableId)
	end
end

-- O que o arremessável faz ao fim do FuseDuration
local function detonate(grenade: Airborne)
	if grenade.throwable.FuseEffect == "Smoke" then
		SmokeCloudService.open(grenade.team.Name, grenade.state.position)
		return
	end

	ExplosionResolver.explode({
		thrower = grenade.thrower,
		team = grenade.team,
		throwable = grenade.throwable,
		explosion = grenade.throwable.Explosion :: ThrowableConfig.Explosion,
		position = grenade.state.position,
	})
end

local function update()
	local now = os.clock()
	for flightId, grenade in airborne do
		local fuse = grenade.throwable.FuseDuration
		local elapsed = math.min(now - grenade.thrownAt, fuse)
		while grenade.simulated + TIME_STEP <= elapsed do
			grenade.state = ThrowableTrajectoryModule.step(grenade.state)
			grenade.simulated += TIME_STEP
		end

		if now - grenade.thrownAt < fuse then
			continue
		end

		-- Antes do dano, para os efeitos não esperarem por ele
		finish(flightId, grenade.state.position)
		detonate(grenade)
	end
end

local function removePlayer(player: Player)
	supplies[player] = nil
	for flightId, grenade in airborne do
		if grenade.thrower == player then
			finish(flightId, nil)
		end
	end
end

-- Tira do ar tudo o que foi arremessado, sem explodir nem abrir
function ThrowableService.cancelFlights()
	for flightId in airborne do
		finish(flightId, nil)
	end
end

function ThrowableService.init()
	for throwableId in ThrowableConfig.Throwables do
		templates[throwableId] = WeaponToolFactory.create(throwableId)
	end

	Players.PlayerRemoving:Connect(removePlayer)
	RunService.Heartbeat:Connect(update)
end

-- A Tool de um nascimento. As unidades só são repostas aqui; sem count, vêm todas
function ThrowableService.createTool(player: Player, throwableId: string, count: number?): Tool
	local supply = {
		throwableId = throwableId,
		count = count or ThrowableConfig.Throwables[throwableId].Count,
		nextThrowTime = 0,
	}
	supplies[player] = supply
	notifyCount(player, supply)

	return templates[throwableId]:Clone()
end

-- As unidades que restam da última vida
function ThrowableService.getCount(player: Player): number
	local supply = supplies[player]

	return if supply then supply.count else 0
end

function ThrowableService.observeCount(observer: CountObserver)
	countObserver = observer
end

function ThrowableService.observeFlights(onThrown: FlightObserver, onExploded: ExplosionObserver)
	flightObserver = onThrown
	explosionObserver = onExploded
end

-- Avisa cada arremesso aceito
function ThrowableService.observeThrow(observer: ThrowObserver)
	table.insert(throwObservers, observer)
end

local function findHeldSupply(player: Player, character: Model): Supply?
	local tool = character:FindFirstChildOfClass("Tool")
	local supply = supplies[player]
	if not tool or not supply or CharacterModule.hasSeveralTools(character) then
		return nil
	end

	return if tool.Name == supply.throwableId then supply else nil
end

local function launch(grenade: Airborne)
	nextFlightId += 1
	airborne[nextFlightId] = grenade

	if flightObserver then
		flightObserver({
			Id = nextFlightId,
			ThrowableId = grenade.throwable.Id,
			Position = grenade.state.position,
			Velocity = grenade.state.velocity,
			ThrownAt = Workspace:GetServerTimeNow(),
		})
	end
end

-- origin e direction já chegam com tipo e valores validados pelo controller.
-- Nada aqui pode pausar a thread: a unidade é conferida e gasta de uma vez
function ThrowableService.throw(player: Player, origin: Vector3, direction: Vector3): Response
	local character, head = CharacterModule.findAlive(player)
	local team = player.Team
	local supply = if character then findHeldSupply(player, character) else nil
	if not character or not head or not team or not supply then
		return reject("You can't throw right now")
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return reject("Still drawing your grenade")
	end

	if supply.count <= 0 then
		return reject(ThrowableConfig.EmptyMessage)
	end

	local now = os.clock()
	if now < supply.nextThrowTime - ThrowableConfig.Server.ThrowIntervalTolerance then
		return reject("Throwing too fast")
	end

	if
		(origin - head.Position).Magnitude > ThrowableConfig.Server.MaxOriginDistance
		or not ThrowableTrajectoryModule.isOriginReachable(character, head, origin)
	then
		return reject("Invalid throw origin")
	end

	supply.count -= 1
	supply.nextThrowTime = now + ThrowableConfig.ThrowInterval
	CharacterDamageModule.endSpawnProtection(character)
	notifyCount(player, supply)
	character:SetAttribute(ThrowableConfig.ThrownAtAttribute, Workspace:GetServerTimeNow())
	for _, observer in throwObservers do
		observer(player)
	end
	launch({
		thrower = player,
		team = team,
		throwable = ThrowableConfig.Throwables[supply.throwableId],
		state = { position = origin, velocity = ThrowableTrajectoryModule.getVelocity(direction) },
		thrownAt = now,
		simulated = 0,
	})

	return { Success = true, Message = "Thrown" }
end

return table.freeze(ThrowableService)
