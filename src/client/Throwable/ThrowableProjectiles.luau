--!strict
-- As granadas no ar neste client: repetem o voo do server, só visual. Quem decide onde e quando
-- explode é o server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableTrajectoryModule =
	require(ReplicatedStorage.Shared.Modules.ThrowableTrajectoryModule)
local ViewModelBuilder = require(script.Parent.Parent.ViewModel.ViewModelBuilder)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local TIME_STEP = ThrowableConfig.Flight.TimeStep
-- Sem o aviso do server, a granada não fica parada no mapa para sempre
local LOST_AFTER = 2
local POOL_SIZE = 8
-- Abaixo disso (parada ou caindo reto), não há eixo para girar
local MIN_SPIN_AXIS = 1e-3

type Projectile = {
	model: Model,
	throwableId: string,
	previous: ThrowableTrajectoryModule.State,
	current: ThrowableTrajectoryModule.State,
	thrownAt: number,
	simulated: number,
}

local folder = Instance.new("Folder")
folder.Name = "Throwables"
folder.Parent = workspace

local pools: { [string]: ObjectPoolModule.ObjectPool<Model> } = {}
for throwableId in ThrowableConfig.Throwables do
	pools[throwableId] = ObjectPoolModule.new({
		Create = function(): Model
			local model = ViewModelBuilder.buildParts(ViewModelConfig.Items[throwableId])
			model.WorldPivot = CFrame.identity
			return model
		end,
		OnAcquire = function(model: Model)
			model.Parent = folder
		end,
		OnRelease = function(model: Model)
			model.Parent = nil
		end,
		InitialSize = POOL_SIZE,
	})
end

local projectiles: { [number]: Projectile } = {}
local connection: RBXScriptConnection? = nil

local ThrowableProjectiles = {}

function ThrowableProjectiles.remove(flightId: number)
	local projectile = projectiles[flightId]
	if not projectile then
		return
	end

	projectiles[flightId] = nil
	pools[projectile.throwableId]:Release(projectile.model)
	if not next(projectiles) and connection then
		connection:Disconnect()
		connection = nil
	end
end

-- Rola no sentido em que anda, e para de girar quando para
local function spin(model: Model, position: Vector3)
	local pivot = model:GetPivot()
	local travel = position - pivot.Position
	local axis = travel:Cross(-Vector3.yAxis)
	local rotation = pivot.Rotation
	if axis.Magnitude > MIN_SPIN_AXIS then
		local angle = travel.Magnitude * ThrowableConfig.Animation.SpinPerStud
		rotation = CFrame.fromAxisAngle(axis.Unit, angle) * rotation
	end

	model:PivotTo(CFrame.new(position) * rotation)
end

local function advance(projectile: Projectile, fuse: number, elapsed: number)
	while projectile.simulated + TIME_STEP <= math.min(elapsed, fuse) do
		projectile.previous = projectile.current
		projectile.current = ThrowableTrajectoryModule.step(projectile.current)
		projectile.simulated += TIME_STEP
	end

	local alpha = math.clamp((elapsed - projectile.simulated) / TIME_STEP, 0, 1)
	local position = projectile.previous.position:Lerp(projectile.current.position, alpha)
	spin(projectile.model, position)
end

local function update()
	local now = workspace:GetServerTimeNow()
	for flightId, projectile in projectiles do
		local fuse = ThrowableConfig.Throwables[projectile.throwableId].FuseDuration
		local elapsed = now - projectile.thrownAt
		if elapsed > fuse + LOST_AFTER then
			ThrowableProjectiles.remove(flightId)
			continue
		end

		advance(projectile, fuse, elapsed)
	end
end

function ThrowableProjectiles.add(flight: ThrowableConfig.Flight)
	local pool = pools[flight.ThrowableId]
	if not pool then
		return
	end

	local state = { position = flight.Position, velocity = flight.Velocity }
	local model = pool:Acquire()
	model:PivotTo(CFrame.new(flight.Position))
	projectiles[flight.Id] = {
		model = model,
		throwableId = flight.ThrowableId,
		previous = state,
		current = state,
		thrownAt = flight.ThrownAt,
		simulated = 0,
	}
	connection = connection or RunService.RenderStepped:Connect(update)
end

return table.freeze(ThrowableProjectiles)
