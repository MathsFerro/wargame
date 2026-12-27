--!strict
-- Desenha um escudo com faixas horizontais, inteiro ou rachado ao meio, sem imagem. As faixas
-- do contorno ficam atrás das do preenchimento, e a união delas forma a borda. No rachado, cada
-- metade tem o próprio Frame, para poder cair sozinha.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)

local CONFIG = CombatFeedbackConfig.ShieldBadge
local OUTLINE_ZINDEX = 1
local FILL_ZINDEX = 2
local HALF_WIDTH = CONFIG.Size.X // 2

-- Halves só existe no rachado: a esquerda e depois a direita
export type ShieldIcon = { Container: Frame, Parts: { Frame }, Halves: { Frame } }

-- Um pedaço de uma faixa, de left até right
type Span = { left: number, right: number, top: number }

local function createRect(icon: ShieldIcon, parent: Frame, span: Span, isOutline: boolean)
	local grow = if isOutline then CONFIG.OutlineThickness else 0
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = if isOutline then CONFIG.OutlineColor else CONFIG.Color
	frame.ZIndex = if isOutline then OUTLINE_ZINDEX else FILL_ZINDEX
	frame.Position = UDim2.fromOffset(span.left - grow, span.top - grow)
	frame.Size = UDim2.fromOffset(span.right - span.left + grow * 2, CONFIG.RowHeight + grow * 2)
	frame.Parent = parent
	table.insert(icon.Parts, frame)
end

-- span é medido a partir do canto de parent
local function addSpan(icon: ShieldIcon, parent: Frame, span: Span)
	createRect(icon, parent, span, true)
	createRect(icon, parent, span, false)
end

-- Largura da faixa: reta em cima e afinando em curva até a ponta. progress vai de 0 a 1
local function computeWidth(progress: number): number
	local shoulder = CONFIG.ShoulderFraction
	local taper = math.max(progress - shoulder, 0) / (1 - shoulder)

	return math.max(math.round(CONFIG.Size.X * (1 - taper * taper)), CONFIG.RowHeight)
end

local function addBrokenRow(icon: ShieldIcon, row: number, span: Span)
	local side = if (row // CONFIG.CrackRows) % 2 == 0 then -1 else 1
	local crack = HALF_WIDTH + side * CONFIG.CrackZigzag
	local leftEnd = math.min(crack - CONFIG.CrackWidth // 2, span.right)
	local rightStart = math.max(crack + math.ceil(CONFIG.CrackWidth / 2), span.left)

	if leftEnd > span.left then
		addSpan(icon, icon.Halves[1], { left = span.left, right = leftEnd, top = span.top })
	end
	if span.right > rightStart then
		local top = span.top + CONFIG.CrackDrop
		local left = rightStart - HALF_WIDTH
		local right = span.right - HALF_WIDTH
		addSpan(icon, icon.Halves[2], { left = left, right = right, top = top })
	end
end

-- Metade da largura, para girar em torno do próprio centro
local function createHalf(parent: Frame, left: number): Frame
	local half = Instance.new("Frame")
	half.Position = UDim2.fromOffset(left, 0)
	half.Size = UDim2.fromOffset(HALF_WIDTH, CONFIG.Size.Y)
	half.BackgroundTransparency = 1
	half.Parent = parent

	return half
end

local function createShieldIcon(parent: Instance, isBroken: boolean): ShieldIcon
	local container = Instance.new("Frame")
	container.Name = if isBroken then "BrokenShield" else "Shield"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	local icon: ShieldIcon = { Container = container, Parts = {}, Halves = {} }
	if isBroken then
		icon.Halves = { createHalf(container, 0), createHalf(container, HALF_WIDTH) }
	end
	local rows = CONFIG.Size.Y // CONFIG.RowHeight
	for row = 0, rows - 1 do
		local width = computeWidth(row / rows)
		local left = (CONFIG.Size.X - width) // 2
		local span = { left = left, right = left + width, top = row * CONFIG.RowHeight }
		if isBroken then
			addBrokenRow(icon, row, span)
		else
			addSpan(icon, container, span)
		end
	end

	return icon
end

return createShieldIcon
