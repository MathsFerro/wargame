--!strict
-- Ícones da loja, desenhados por código: a lata de ração, a submetralhadora e o coração do
-- Self-revive.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local RATION_SIZE = Vector2.new(64, 64)
local SMG_SIZE = Vector2.new(96, 48)
local HEART_SIZE = Vector2.new(44, 34)

type Piece = {
	position: Vector2,
	size: Vector2,
	color: Color3,
	isBorderless: boolean?, -- para peças que formam uma só figura
}

-- De trás para a frente, em pixels do canto do ícone
local RATION: { Piece } = {
	{
		position = Vector2.new(10, 10),
		size = Vector2.new(44, 50),
		color = ShopConfig.RationCanColor,
	},
	{ position = Vector2.new(6, 6), size = Vector2.new(52, 9), color = ShopConfig.RationRimColor },
	{ position = Vector2.new(6, 53), size = Vector2.new(52, 9), color = ShopConfig.RationRimColor },
	{
		position = Vector2.new(10, 24),
		size = Vector2.new(44, 22),
		color = ShopConfig.RationLabelColor,
	},
	{ position = Vector2.new(22, 1), size = Vector2.new(20, 5), color = ShopConfig.RationRimColor },
}

local SMG: { Piece } = {
	-- Coronha, punho e carregador
	{ position = Vector2.new(2, 12), size = Vector2.new(22, 8), color = ShopConfig.GunColor },
	{ position = Vector2.new(2, 14), size = Vector2.new(8, 18), color = ShopConfig.GunColor },
	-- Em degraus: o ScrollingFrame não recorta peças com Rotation, que vazariam da aba
	{ position = Vector2.new(30, 30), size = Vector2.new(11, 12), color = ShopConfig.GunColor },
	{ position = Vector2.new(33, 22), size = Vector2.new(11, 12), color = ShopConfig.GunColor },
	{ position = Vector2.new(54, 32), size = Vector2.new(10, 13), color = ShopConfig.GunColor },
	{ position = Vector2.new(52, 22), size = Vector2.new(10, 13), color = ShopConfig.GunColor },
	-- Corpo, cano, miras e o detalhe amarelo
	{ position = Vector2.new(20, 10), size = Vector2.new(52, 16), color = ShopConfig.GunColor },
	{ position = Vector2.new(70, 13), size = Vector2.new(24, 7), color = ShopConfig.GunColor },
	{ position = Vector2.new(26, 4), size = Vector2.new(6, 8), color = ShopConfig.GunColor },
	{ position = Vector2.new(64, 4), size = Vector2.new(5, 8), color = ShopConfig.GunColor },
	{
		position = Vector2.new(34, 16),
		size = Vector2.new(26, 4),
		color = ShopConfig.GunAccentColor,
	},
}

-- Em degraus. O contorno é a mesma figura, 2 px maior, por trás
local HEART_ROWS: { { position: Vector2, size: Vector2 } } = {
	{ position = Vector2.new(7, 2), size = Vector2.new(10, 5) },
	{ position = Vector2.new(27, 2), size = Vector2.new(10, 5) },
	{ position = Vector2.new(2, 7), size = Vector2.new(40, 10) },
	{ position = Vector2.new(7, 17), size = Vector2.new(30, 5) },
	{ position = Vector2.new(12, 22), size = Vector2.new(20, 5) },
	{ position = Vector2.new(17, 27), size = Vector2.new(10, 5) },
}
local HEART_BORDER = Vector2.new(2, 2)

local function createHeart(): { Piece }
	local pieces: { Piece } = {}
	for _, row in HEART_ROWS do
		table.insert(pieces, {
			position = row.position - HEART_BORDER,
			size = row.size + HEART_BORDER * 2,
			color = ui.BorderColor,
			isBorderless = true,
		})
	end
	for _, row in HEART_ROWS do
		table.insert(pieces, {
			position = row.position,
			size = row.size,
			color = ShopConfig.HeartColor,
			isBorderless = true,
		})
	end

	return pieces
end

local HEART = createHeart()

local ShopIcons = {}

local function draw(pieces: { Piece }, size: Vector2, parent: Instance): Frame
	local icon = Instance.new("Frame")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Size = UDim2.fromOffset(size.X, size.Y)
	icon.BackgroundTransparency = 1
	icon.Parent = parent

	for index, piece in pieces do
		local shape = SettingsElements.createFrame(piece.color, 0, icon)
		shape.Position = UDim2.fromOffset(piece.position.X, piece.position.Y)
		shape.Size = UDim2.fromOffset(piece.size.X, piece.size.Y)
		shape.ZIndex = index
		if not piece.isBorderless then
			SettingsElements.addCorner(shape)
			SettingsElements.addBorder(ui.BorderColor, shape)
		end
	end

	return icon
end

-- Todos nascem com a âncora no centro; a posição é de quem chama
function ShopIcons.createRation(parent: Instance): Frame
	return draw(RATION, RATION_SIZE, parent)
end

function ShopIcons.createSmg(parent: Instance): Frame
	return draw(SMG, SMG_SIZE, parent)
end

function ShopIcons.createHeart(parent: Instance): Frame
	return draw(HEART, HEART_SIZE, parent)
end

return table.freeze(ShopIcons)
