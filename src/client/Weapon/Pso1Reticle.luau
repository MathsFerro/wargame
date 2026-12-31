--!strict
-- Retículo da luneta da VSS, no desenho do PSO-1: a seta do centro, com a ponta no centro exato da
-- tela, três setas abaixo, a escala lateral e o telêmetro. Só a do centro mira: a bala não cai.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local SCOPE = CombatHudConfig.Scope
local RETICLE = SCOPE.Pso1
local CENTER = Vector2.new(0.5, 0.5)
local DIAGONAL = math.sqrt(0.5)

type Stroke = { Color: Color3, Thickness: number }

local FINE: Stroke = { Color = SCOPE.ReticleColor, Thickness = RETICLE.LineThickness }

local Pso1Reticle = {}

-- Pontos em fração do visor, a partir do centro, com o Y para baixo
local function createSegment(from: Vector2, to: Vector2, stroke: Stroke, parent: Instance): Frame
	local middle = CENTER + (from + to) / 2
	local delta = to - from

	local segment = Instance.new("Frame")
	segment.AnchorPoint = CENTER
	segment.Position = UDim2.fromScale(middle.X, middle.Y)
	segment.Size = UDim2.fromScale(delta.Magnitude, stroke.Thickness)
	segment.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	segment.BackgroundColor3 = stroke.Color
	segment.BorderSizePixel = 0
	segment.Parent = parent

	return segment
end

-- Seta que aponta para cima, com a ponta de fora do traço exatamente em `tip`. side é -1 na haste
-- esquerda e 1 na direita
local function createArrowArm(
	tip: Vector2,
	length: number,
	side: number,
	stroke: Stroke,
	parent: Instance
): Frame
	local along = Vector2.new(side, 1) * DIAGONAL
	local inward = Vector2.new(-side, 1) * DIAGONAL
	local start = tip + inward * (stroke.Thickness / 2)

	return createSegment(start, start + along * length, stroke, parent)
end

local function addArrows(lines: { Frame }, parent: Instance)
	local center: Stroke = { Color = SCOPE.DotColor, Thickness = RETICLE.CenterThickness }
	for _, side in { -1, 1 } do
		table.insert(
			lines,
			createArrowArm(Vector2.zero, RETICLE.CenterArmLength, side, center, parent)
		)
		for _, height in RETICLE.LowerArrows do
			local tip = Vector2.new(0, height)
			table.insert(lines, createArrowArm(tip, RETICLE.LowerArmLength, side, FINE, parent))
		end
	end

	local post = RETICLE.Post
	table.insert(
		lines,
		createSegment(Vector2.new(0, post.Top), Vector2.new(0, post.Bottom), FINE, parent)
	)
end

local function addSideScale(lines: { Frame }, parent: Instance)
	local scale = RETICLE.SideScale
	local bar: Stroke = { Color = SCOPE.ReticleColor, Thickness = scale.BarThickness }
	for _, side in { -1, 1 } do
		for index = 1, scale.TickCount do
			local isLong = index % scale.LongTickEvery == 0
			local height = if isLong then scale.LongTickHeight else scale.TickHeight
			local top = Vector2.new(side * index * scale.TickSpacing, 0)
			table.insert(lines, createSegment(top, top + Vector2.new(0, height), FINE, parent))
		end
		table.insert(
			lines,
			createSegment(
				Vector2.new(side * scale.BarStart, 0),
				Vector2.new(side * scale.BarEnd, 0),
				bar,
				parent
			)
		)
	end
end

local function addRangefinder(lines: { Frame }, parent: Instance)
	local rangefinder = RETICLE.Rangefinder
	table.insert(lines, createSegment(rangefinder.BaseStart, rangefinder.BaseEnd, FINE, parent))
	for index = 2, #rangefinder.Curve do
		table.insert(
			lines,
			createSegment(rangefinder.Curve[index - 1], rangefinder.Curve[index], FINE, parent)
		)
	end
end

-- Retorna os traços, para quem controla a opacidade
function Pso1Reticle.create(parent: Instance): { Frame }
	local lines: { Frame } = {}
	addSideScale(lines, parent)
	addRangefinder(lines, parent)
	addArrows(lines, parent)

	return lines
end

return table.freeze(Pso1Reticle)
