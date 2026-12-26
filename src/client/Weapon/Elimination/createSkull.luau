--!strict
-- Desenho da caveirinha, feito por código e centrado no ponto (0, 0) do pai.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local CONFIG = CombatHudConfig.KillIcon
local CENTER = Vector2.new(0.5, 0.5)

-- Retângulo em pixels, medido do centro do ícone. roundness 1 vira círculo ou pílula
type Shape = { x: number, y: number, width: number, height: number, roundness: number }

local BONES: { Shape } = {
	{ x = 0, y = -4, width = 30, height = 26, roundness = 1 }, -- crânio
	{ x = 0, y = 9, width = 18, height = 12, roundness = 0.4 }, -- mandíbula
}
local DETAILS: { Shape } = {
	{ x = -7, y = -3, width = 9, height = 9, roundness = 1 }, -- olhos
	{ x = 7, y = -3, width = 9, height = 9, roundness = 1 },
	{ x = 0, y = 4, width = 4, height = 5, roundness = 1 }, -- nariz
	{ x = -3, y = 12, width = 2, height = 6, roundness = 0 }, -- vãos entre os dentes
	{ x = 3, y = 12, width = 2, height = 6, roundness = 0 },
}

local function createShape(shape: Shape, color: Color3, zIndex: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = CENTER
	frame.Position = UDim2.fromOffset(shape.x, shape.y)
	frame.Size = UDim2.fromOffset(shape.width, shape.height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(shape.roundness / 2, 0)
	corner.Parent = frame

	return frame
end

-- O contorno fica em uma camada atrás, para não riscar a junção do crânio com a mandíbula
local function createSkull(parent: Instance)
	for _, shape in BONES do
		local outline = createShape(shape, CONFIG.OutlineColor, 1, parent)
		local stroke = Instance.new("UIStroke")
		stroke.Color = CONFIG.OutlineColor
		stroke.Thickness = CONFIG.OutlineThickness
		stroke.Parent = outline

		createShape(shape, CONFIG.Color, 2, parent)
	end

	for _, shape in DETAILS do
		createShape(shape, CONFIG.DetailColor, 3, parent)
	end
end

return createSkull
