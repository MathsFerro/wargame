--!strict
-- Caveira de soldado, com capacete, em pixels, no estilo da fonte do jogo. É desenhada com poucos
-- retângulos sobrepostos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local CONFIG = CombatHudConfig.KillIcon
local GRID_SIZE = 11

-- Em pixels do desenho, a partir do canto de cima, à esquerda
type Block = { x: number, y: number, width: number, height: number }

-- Um dentro do outro, e não lado a lado, para não abrir frestas quando a caveira gira ou encolhe
local SILHOUETTE: { Block } = {
	{ x = 3, y = 0, width = 5, height = 11 },
	{ x = 2, y = 1, width = 7, height = 10 },
	{ x = 1, y = 2, width = 9, height = 7 },
	{ x = 0, y = 4, width = 11, height = 2 },
}

local HELMET: { Block } = {
	{ x = 3, y = 0, width = 5, height = 5 },
	{ x = 2, y = 1, width = 7, height = 4 },
	{ x = 1, y = 2, width = 9, height = 3 },
	{ x = 0, y = 4, width = 11, height = 1 },
}

local HOLES: { Block } = {
	-- Sombra da aba do capacete
	{ x = 0, y = 5, width = 11, height = 1 },
	-- Olhos, que começam na sombra da aba
	{ x = 2, y = 5, width = 2, height = 3 },
	{ x = 7, y = 5, width = 2, height = 3 },
	-- Nariz
	{ x = 5, y = 8, width = 1, height = 1 },
	-- Vãos entre os dentes
	{ x = 3, y = 10, width = 1, height = 1 },
	{ x = 5, y = 10, width = 1, height = 1 },
	{ x = 7, y = 10, width = 1, height = 1 },
}

local SkullIcon = {}

-- margin aumenta cada retângulo para todos os lados, em pixels da tela
local function drawBlocks(parent: Instance, blocks: { Block }, color: Color3, margin: number)
	for _, block in blocks do
		local frame = Instance.new("Frame")
		-- Em fração do quadro: o Offset só aceita inteiros e entortaria o desenho
		frame.Position = UDim2.new(block.x / GRID_SIZE, -margin, block.y / GRID_SIZE, -margin)
		frame.Size =
			UDim2.new(block.width / GRID_SIZE, margin * 2, block.height / GRID_SIZE, margin * 2)
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Parent = parent
	end
end

-- Desenha centrado na origem do parent. O contorno vem primeiro, para ficar por baixo
function SkullIcon.draw(parent: Instance)
	local canvas = Instance.new("Frame")
	canvas.Name = "SkullIcon"
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Size = UDim2.fromOffset(CONFIG.Size, CONFIG.Size)
	canvas.BackgroundTransparency = 1
	canvas.Parent = parent

	drawBlocks(canvas, SILHOUETTE, CONFIG.OutlineColor, CONFIG.OutlineThickness)
	drawBlocks(canvas, SILHOUETTE, CONFIG.Color, 0)
	drawBlocks(canvas, HELMET, CONFIG.HelmetColor, 0)
	drawBlocks(canvas, HOLES, CONFIG.HoleColor, 0)
end

return SkullIcon
