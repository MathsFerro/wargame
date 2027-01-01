--!strict
-- A coroa do VIP, desenhada por código, para a loja e o Scoreboard. Sem peças giradas: o
-- ScrollingFrame não as recorta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

-- Grade em que as peças são descritas; o tamanho final é de quem chama
local GRID = Vector2.new(14, 10)

-- Cada peça é { x, y, largura, altura } na grade: três pontas, os degraus entre elas e a base
local PIECES = {
	{ 0, 1, 2, 5 },
	{ 6, 0, 2, 6 },
	{ 12, 1, 2, 5 },
	{ 2, 3, 2, 3 },
	{ 10, 3, 2, 3 },
	{ 4, 5, 2, 1 },
	{ 8, 5, 2, 1 },
	{ 0, 6, 14, 4 },
}

local CrownIcon = {}

local function drawPieces(color: Color3, inflate: number, zIndex: number, parent: Instance)
	for _, piece in PIECES do
		local shape = Instance.new("Frame")
		shape.BorderSizePixel = 0
		shape.BackgroundColor3 = color
		shape.Position = UDim2.new(piece[1] / GRID.X, -inflate, piece[2] / GRID.Y, -inflate)
		shape.Size = UDim2.new(piece[3] / GRID.X, inflate * 2, piece[4] / GRID.Y, inflate * 2)
		shape.ZIndex = zIndex
		shape.Parent = parent
	end
end

-- Nasce com a âncora no centro. O contorno, se houver, são as mesmas peças maiores, atrás: um
-- UIStroke por peça riscaria o meio da coroa
function CrownIcon.create(
	size: Vector2,
	parent: Instance,
	outline: { Color: Color3, Thickness: number }?
): Frame
	local icon = Instance.new("Frame")
	icon.Name = "Crown"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Size = UDim2.fromOffset(size.X, size.Y)
	icon.BackgroundTransparency = 1
	icon.Parent = parent

	if outline then
		drawPieces(outline.Color, outline.Thickness, 1, icon)
	end
	drawPieces(VipConfig.GoldColor, 0, 2, icon)

	return icon
end

return table.freeze(CrownIcon)
