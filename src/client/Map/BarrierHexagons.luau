--!strict
-- As linhas dos hexágonos em volta de um ponto da barreira. A malha se repete: ao andar, as mesmas
-- linhas passam para as células vizinhas, e o desenho parece parado no mundo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapBarrierConfig = require(ReplicatedStorage.Shared.MapBarrierConfig)

local HEXAGON = MapBarrierConfig.Hexagon
local WAVE = MapBarrierConfig.Wave
local RADIUS = MapBarrierConfig.Radius
local CELL_WIDTH = math.sqrt(3) * HEXAGON.Side
local ROW_HEIGHT = 1.5 * HEXAGON.Side
-- Cada célula desenha três dos seis lados; os outros são das vizinhas
local SIDE_ANGLES = { 0, math.pi / 3, 2 * math.pi / 3 }

type Line = {
	part: Part,
	offset: Vector2, -- do centro da célula central
	rotation: CFrame,
}

export type BarrierHexagons = {
	update: (self: BarrierHexagons, center: Vector2, strength: number, now: number) -> (),
}

local BarrierHexagons = {}
BarrierHexagons.__index = BarrierHexagons

local function toPoint(column: number, row: number): Vector2
	return Vector2.new(CELL_WIDTH * (column + row / 2), ROW_HEIGHT * row)
end

local function findCell(point: Vector2): (number, number)
	local row = math.round(point.Y / ROW_HEIGHT)

	return math.round(point.X / CELL_WIDTH - row / 2), row
end

local function createPart(parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = "HexagonLine"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = MapBarrierConfig.Color
	part.Size = Vector3.new(HEXAGON.Side, HEXAGON.LineThickness, HEXAGON.LineDepth)
	part.Transparency = 1
	part.Parent = parent

	return part
end

local function createLines(parent: Instance): { Line }
	local lines: { Line } = {}
	-- Uma célula a mais, porque o centro da região fica em qualquer ponto da célula central
	local reach = RADIUS + CELL_WIDTH
	local count = math.ceil(reach / ROW_HEIGHT)
	for row = -count, count do
		for column = -2 * count, 2 * count do
			for _, angle in SIDE_ANGLES do
				local normal = Vector2.new(math.cos(angle), math.sin(angle))
				local offset = toPoint(column, row) + normal * CELL_WIDTH / 2
				if offset.Magnitude <= reach then
					table.insert(lines, {
						part = createPart(parent),
						offset = offset,
						rotation = CFrame.Angles(0, 0, angle + math.pi / 2),
					})
				end
			end
		end
	end

	return lines
end

-- wall tem a origem no meio da barreira, e as linhas ficam no plano X e Y dele
function BarrierHexagons.new(wall: CFrame, halfLength: number, parent: Instance): BarrierHexagons
	local self = setmetatable({
		_wall = wall,
		_halfLength = halfLength,
		_lines = createLines(parent),
		_cell = nil :: Vector2?,
		_cellPoint = Vector2.zero,
	}, BarrierHexagons)

	return (self :: any) :: BarrierHexagons
end

local function moveTo(self: any, column: number, row: number)
	local cell = Vector2.new(column, row)
	if self._cell == cell then
		return
	end
	self._cell = cell
	self._cellPoint = toPoint(column, row)

	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	for _, line in self._lines :: { Line } do
		local point = self._cellPoint + line.offset
		table.insert(parts, line.part)
		table.insert(cframes, self._wall * CFrame.new(point.X, point.Y, 0) * line.rotation)
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function BarrierHexagons.update(self: any, center: Vector2, strength: number, now: number)
	moveTo(self, findCell(center))

	for _, line in self._lines :: { Line } do
		local point = self._cellPoint + line.offset
		local distance = (point - center).Magnitude
		local falloff = math.clamp(1 - distance / RADIUS, 0, 1)
		local wave = (1 + math.sin(distance * WAVE.Spacing - now * WAVE.Speed)) / 2
		local opacity = strength * math.sqrt(falloff) * (1 - WAVE.Strength * wave)
		-- Na quina, as linhas não passam da outra barreira
		local isInside = math.abs(point.X) <= self._halfLength
		line.part.Transparency = if isInside then 1 - opacity * (1 - HEXAGON.Transparency) else 1
	end
end

return table.freeze({ new = BarrierHexagons.new })
