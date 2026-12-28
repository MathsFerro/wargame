--!strict
-- Linha pontilhada do arremesso até o primeiro impacto. Os pontos são criados uma vez e
-- reaproveitados.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableTrajectoryModule =
	require(ReplicatedStorage.Shared.Modules.ThrowableTrajectoryModule)

local LINE = ThrowableConfig.Line

-- De onde e para onde a linha foi desenhada pela última vez
type View = { position: Vector3, direction: Vector3, time: number }

type State = { _folder: Folder, _dots: { Part }, _view: View? }

local TrajectoryLine = {}
TrajectoryLine.__index = TrajectoryLine

export type TrajectoryLine = typeof(setmetatable({} :: State, TrajectoryLine))

local function createDot(parent: Instance): Part
	local dot = Instance.new("Part")
	dot.Shape = Enum.PartType.Ball
	dot.Color = LINE.Color
	dot.Material = Enum.Material.Neon
	dot.Transparency = 1
	dot.Anchored = true
	dot.CanCollide = false
	dot.CanTouch = false
	dot.CanQuery = false
	dot.CastShadow = false
	dot.Parent = parent

	return dot
end

function TrajectoryLine.new(): TrajectoryLine
	local folder = Instance.new("Folder")
	folder.Name = "TrajectoryLine"
	folder.Parent = workspace

	local dots = {}
	for _ = 1, LINE.MaxDots do
		table.insert(dots, createDot(folder))
	end

	return setmetatable({ _folder = folder, _dots = dots, _view = nil :: View? }, TrajectoryLine)
end

-- Pontos a cada Spacing studs de caminho, e o do impacto
local function findPoints(
	origin: Vector3,
	velocity: Vector3,
	duration: number
): ({ Vector3 }, Vector3?)
	local points: { Vector3 } = {}
	local state: ThrowableTrajectoryModule.State = { position = origin, velocity = velocity }
	local travelled = 0
	local nextDistance = LINE.StartDistance

	for _ = 1, math.floor(duration / ThrowableConfig.Flight.TimeStep) do
		local nextState, hasHit = ThrowableTrajectoryModule.step(state)
		local segment = nextState.position - state.position
		local length = segment.Magnitude
		while nextDistance <= travelled + length and #points < LINE.MaxDots - 1 do
			table.insert(points, state.position + segment.Unit * (nextDistance - travelled))
			nextDistance += LINE.Spacing
		end
		travelled += length
		state = nextState

		if hasHit then
			return points, state.position
		end
	end

	return points, nil
end

local function placeDot(dot: Part, position: Vector3, size: number)
	dot.Size = Vector3.one * size
	dot.Position = position
	dot.Transparency = LINE.Transparency
end

-- true se é hora de refazer a linha. Quem recebe true deve chamar show
function TrajectoryLine.tryRefresh(
	self: TrajectoryLine,
	position: Vector3,
	direction: Vector3
): boolean
	local now = os.clock()
	local view = self._view
	if view then
		local elapsed = now - view.time
		local hasMoved = (position - view.position).Magnitude > LINE.PositionTolerance
			or (direction - view.direction).Magnitude > LINE.DirectionTolerance
		if elapsed < LINE.MinRefreshInterval then
			return false
		end
		if not hasMoved and elapsed < LINE.IdleRefreshInterval then
			return false
		end
	end

	self._view = { position = position, direction = direction, time = now }

	return true
end

function TrajectoryLine.show(
	self: TrajectoryLine,
	origin: Vector3,
	velocity: Vector3,
	duration: number
)
	local points, impact = findPoints(origin, velocity, duration)
	for index, dot in self._dots do
		local point = points[index]
		if point then
			placeDot(dot, point, LINE.DotSize)
		elseif impact and index == #points + 1 then
			placeDot(dot, impact, LINE.ImpactDotSize)
		else
			dot.Transparency = 1
		end
	end
end

function TrajectoryLine.hide(self: TrajectoryLine)
	if not self._view then
		return
	end

	self._view = nil
	for _, dot in self._dots do
		dot.Transparency = 1
	end
end

function TrajectoryLine.Destroy(self: TrajectoryLine)
	self._folder:Destroy()
	table.clear(self._dots)
end

return TrajectoryLine
