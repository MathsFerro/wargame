--!strict
-- Ícones dos botões de toque, desenhados com Frames. As coordenadas vão de 0 a 1 dentro de um
-- quadrado, com o Y para baixo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeanConfig = require(ReplicatedStorage.Shared.LeanConfig)
local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

type Canvas = {
	holder: Frame,
	side: number, -- em pixels, porque o UIStroke não aceita fração
	fills: { Frame },
	strokes: { UIStroke },
}

local STROKE = 0.11 -- grossura dos traços
local FULL_CORNER = UDim.new(0.5, 0)

local function addFrame(canvas: Canvas, center: Vector2, size: Vector2, corner: UDim?): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.one / 2
	frame.Position = UDim2.fromScale(center.X, center.Y)
	frame.Size = UDim2.fromScale(size.X, size.Y)
	frame.BorderSizePixel = 0
	frame.Parent = canvas.holder

	if corner then
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = corner
		uiCorner.Parent = frame
	end

	return frame
end

local function addBlock(canvas: Canvas, center: Vector2, size: Vector2, corner: UDim?)
	table.insert(canvas.fills, addFrame(canvas, center, size, corner))
end

local function addDot(canvas: Canvas, center: Vector2, diameter: number)
	addBlock(canvas, center, Vector2.one * diameter, FULL_CORNER)
end

-- Traço de pontas redondas entre dois pontos
local function addLine(canvas: Canvas, from: Vector2, to: Vector2, thickness: number?)
	local width = thickness or STROKE
	local delta = to - from
	local size = Vector2.new(delta.Magnitude + width, width)
	local frame = addFrame(canvas, (from + to) / 2, size, FULL_CORNER)
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	table.insert(canvas.fills, frame)
end

-- diameter é o de fora do anel
local function addRing(canvas: Canvas, center: Vector2, diameter: number)
	local hole = Vector2.one * (diameter - 2 * STROKE)
	local frame = addFrame(canvas, center, hole, FULL_CORNER)
	frame.BackgroundTransparency = 1

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = STROKE * canvas.side
	stroke.Parent = frame
	table.insert(canvas.strokes, stroke)
end

local function drawBullet(canvas: Canvas)
	-- A cápsula arredonda a ponta, e o bloco reto cobre a parte de baixo dela
	addBlock(canvas, Vector2.new(0.5, 0.41), Vector2.new(0.36, 0.62), FULL_CORNER)
	addBlock(canvas, Vector2.new(0.5, 0.56), Vector2.new(0.36, 0.32))
	addBlock(canvas, Vector2.new(0.5, 0.86), Vector2.new(0.44, 0.12))
end

local function drawSight(canvas: Canvas)
	local center = Vector2.one / 2
	addRing(canvas, center, 0.74)
	addDot(canvas, center, 0.14)
	for _, direction in { Vector2.xAxis, -Vector2.xAxis, Vector2.yAxis, -Vector2.yAxis } do
		addLine(canvas, center + direction * 0.26, center + direction * 0.46)
	end
end

-- Seta em círculo, no sentido horário, aberta no alto à direita
local function drawReload(canvas: Canvas)
	local center = Vector2.one / 2
	local radius = 0.34
	local segments = 16
	local startAngle, endAngle = math.rad(-30), math.rad(270)

	local function pointAt(index: number): Vector2
		local angle = startAngle + (endAngle - startAngle) * index / segments

		return center + Vector2.new(math.cos(angle), math.sin(angle)) * radius
	end

	for index = 1, segments do
		addLine(canvas, pointAt(index - 1), pointAt(index))
	end

	local tip = pointAt(segments) + Vector2.new(0.08, 0)
	addLine(canvas, tip, tip + Vector2.new(-0.16, -0.16))
	addLine(canvas, tip, tip + Vector2.new(-0.16, 0.16))
end

-- Boneco de lado, agachado
local function drawCrouch(canvas: Canvas)
	local hip = Vector2.new(0.32, 0.64)
	local knee = Vector2.new(0.7, 0.62)
	addDot(canvas, Vector2.new(0.58, 0.17), 0.26)
	addLine(canvas, Vector2.new(0.49, 0.36), hip, 0.14)
	addLine(canvas, Vector2.new(0.49, 0.4), Vector2.new(0.76, 0.42))
	addLine(canvas, hip, knee)
	addLine(canvas, knee, Vector2.new(0.62, 0.9))
	addLine(canvas, hip, Vector2.new(0.18, 0.9))
end

-- Boneco de frente, inclinado para o lado dado: -1 esquerda, 1 direita
local function drawLean(canvas: Canvas, side: number)
	local function at(x: number, y: number): Vector2
		-- O desenho é o da esquerda, espelhado para a direita
		return Vector2.new(0.5 - side * (x - 0.5), y)
	end

	local hip = at(0.56, 0.62)
	addDot(canvas, at(0.27, 0.18), 0.28)
	addLine(canvas, at(0.37, 0.37), hip, 0.16)
	addLine(canvas, hip, at(0.46, 0.92))
	addLine(canvas, hip, at(0.72, 0.92))
end

local function drawMagnifier(canvas: Canvas)
	addRing(canvas, Vector2.new(0.42, 0.42), 0.72)
	addLine(canvas, Vector2.new(0.68, 0.68), Vector2.new(0.9, 0.9), 0.15)
end

-- Pelo nome do botão
local DRAWINGS: { [string]: (Canvas) -> () } = {
	Fire = drawBullet,
	Aim = drawSight,
	Reload = drawReload,
	Crouch = drawCrouch,
	Zoom = drawMagnifier,
	[LeanConfig.LeftButtonName] = function(canvas)
		drawLean(canvas, -1)
	end,
	[LeanConfig.RightButtonName] = function(canvas)
		drawLean(canvas, 1)
	end,
}

local TouchIcons = {}

-- Desenha o ícone no centro do botão e devolve quem troca a cor dele; nil sem ícone para o nome
function TouchIcons.create(button: GuiButton, buttonSize: number): ((color: Color3) -> ())?
	local draw = DRAWINGS[button.Name]
	if not draw then
		return nil
	end

	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(TouchButtonConfig.IconScale, TouchButtonConfig.IconScale)
	holder.BackgroundTransparency = 1
	holder.Parent = button

	local side = buttonSize * TouchButtonConfig.IconScale
	local canvas: Canvas = { holder = holder, side = side, fills = {}, strokes = {} }
	draw(canvas)

	return function(color: Color3)
		for _, fill in canvas.fills do
			fill.BackgroundColor3 = color
		end
		for _, stroke in canvas.strokes do
			stroke.Color = color
		end
	end
end

return table.freeze(TouchIcons)
