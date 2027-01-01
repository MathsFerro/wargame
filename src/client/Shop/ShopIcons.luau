--!strict
-- Ícones da loja, desenhados por código: a coroa do VIP, uma pessoa e o time (2x XP), a
-- submetralhadora, a seringa do Self-revive, os cubos de terra e a pá da terra em dobro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local CrownIcon = require(script.Parent.Parent.Vip.CrownIcon)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local PEOPLE_SIZE = Vector2.new(72, 56)
local SMG_SIZE = Vector2.new(96, 48)
local SYRINGE_SIZE = Vector2.new(48, 28)
local DIRT_SIZE = Vector2.new(72, 56)
local DIRT_CUBE_SIZE = Vector2.new(26, 26)
-- Os dois de baixo antes do de cima, que se apoia neles
local DIRT_CUBE_POSITIONS = { Vector2.new(8, 29), Vector2.new(38, 29), Vector2.new(23, 1) }
-- Ao lado da pá, um sobre o outro: menores e só dois
local SHOVEL_CUBE_SIZE = Vector2.new(24, 24)
local SHOVEL_CUBE_POSITIONS = { Vector2.new(44, 31), Vector2.new(44, 3) }

type Piece = {
	position: Vector2,
	size: Vector2,
	color: Color3,
	isBorderless: boolean?, -- para detalhes dentro de outra peça
}

-- De trás para a frente, em pixels do canto do ícone. Uma pessoa é "só você"
local PERSON: { Piece } = {
	{ position = Vector2.new(24, 2), size = Vector2.new(24, 22), color = ShopConfig.PersonColor },
	{ position = Vector2.new(17, 27), size = Vector2.new(38, 28), color = ShopConfig.PersonColor },
}

-- Três pessoas são o time: os dois colegas atrás e o comprador na frente
local TEAM: { Piece } = {
	{ position = Vector2.new(4, 8), size = Vector2.new(17, 16), color = ShopConfig.TeammateColor },
	{ position = Vector2.new(1, 26), size = Vector2.new(24, 22), color = ShopConfig.TeammateColor },
	{ position = Vector2.new(51, 8), size = Vector2.new(17, 16), color = ShopConfig.TeammateColor },
	{
		position = Vector2.new(47, 26),
		size = Vector2.new(24, 22),
		color = ShopConfig.TeammateColor,
	},
	{ position = Vector2.new(26, 3), size = Vector2.new(20, 19), color = ShopConfig.PersonColor },
	{ position = Vector2.new(20, 25), size = Vector2.new(32, 29), color = ShopConfig.PersonColor },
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

-- Deitada, com a agulha para a direita, pelo mesmo motivo dos degraus da submetralhadora
local SYRINGE: { Piece } = {
	-- Apoio do polegar, haste e aba
	{
		position = Vector2.new(2, 6),
		size = Vector2.new(4, 16),
		color = ShopConfig.SyringeMetalColor,
	},
	{
		position = Vector2.new(6, 12),
		size = Vector2.new(10, 4),
		color = ShopConfig.SyringeMetalColor,
	},
	{
		position = Vector2.new(14, 3),
		size = Vector2.new(4, 22),
		color = ShopConfig.SyringeMetalColor,
	},
	-- Agulha e o encaixe dela
	{
		position = Vector2.new(37, 13),
		size = Vector2.new(9, 2),
		color = ShopConfig.SyringeMetalColor,
	},
	{
		position = Vector2.new(33, 10),
		size = Vector2.new(4, 8),
		color = ShopConfig.SyringeMetalColor,
	},
	-- Tubo, êmbolo, líquido e as marcas de medida
	{
		position = Vector2.new(18, 6),
		size = Vector2.new(15, 16),
		color = ShopConfig.SyringeGlassColor,
	},
	{
		position = Vector2.new(22, 6),
		size = Vector2.new(3, 16),
		color = ShopConfig.GunColor,
		isBorderless = true,
	},
	{
		position = Vector2.new(25, 6),
		size = Vector2.new(8, 16),
		color = ShopConfig.SyringeLiquidColor,
		isBorderless = true,
	},
	{
		position = Vector2.new(27, 6),
		size = Vector2.new(2, 5),
		color = ShopConfig.GunColor,
		isBorderless = true,
	},
	{
		position = Vector2.new(30, 6),
		size = Vector2.new(2, 5),
		color = ShopConfig.GunColor,
		isBorderless = true,
	},
}

-- Em pé, com o cabo em T e a lâmina de ponta mais estreita
local SHOVEL: { Piece } = {
	{
		position = Vector2.new(16, 6),
		size = Vector2.new(7, 26),
		color = ShopConfig.ShovelHandleColor,
	},
	{
		position = Vector2.new(9, 2),
		size = Vector2.new(21, 7),
		color = ShopConfig.ShovelHandleColor,
	},
	{
		position = Vector2.new(12, 42),
		size = Vector2.new(15, 12),
		color = ShopConfig.ShovelBladeColor,
	},
	{
		position = Vector2.new(7, 29),
		size = Vector2.new(25, 18),
		color = ShopConfig.ShovelBladeColor,
	},
}

-- Cada cubo: a face, o topo mais claro e dois torrões
local function createDirtPieces(positions: { Vector2 }, cubeSize: Vector2): { Piece }
	local pieces: { Piece } = {}
	for _, position in positions do
		table.insert(pieces, {
			position = position,
			size = cubeSize,
			color = BlockConfig.Mound.Color,
		})
		table.insert(pieces, {
			position = position,
			size = Vector2.new(cubeSize.X, 7),
			color = ShopConfig.DirtTopColor,
			isBorderless = true,
		})
		for _, speck in { Vector2.new(5, 12), Vector2.new(15, 18) } do
			table.insert(pieces, {
				position = position + speck,
				size = Vector2.new(5, 4),
				color = ShopConfig.DirtSpeckColor,
				isBorderless = true,
			})
		end
	end

	return pieces
end

local DIRT = createDirtPieces(DIRT_CUBE_POSITIONS, DIRT_CUBE_SIZE)

local function createShovelPieces(): { Piece }
	local pieces = table.clone(SHOVEL)
	for _, piece in createDirtPieces(SHOVEL_CUBE_POSITIONS, SHOVEL_CUBE_SIZE) do
		table.insert(pieces, piece)
	end

	return pieces
end

local SHOVEL_AND_DIRT = createShovelPieces()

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
function ShopIcons.createCrown(parent: Instance): Frame
	return CrownIcon.create(
		ShopConfig.VipCrownSize,
		parent,
		{ Color = ui.BorderColor, Thickness = ShopConfig.VipCrownOutline }
	)
end

function ShopIcons.createPerson(parent: Instance): Frame
	return draw(PERSON, PEOPLE_SIZE, parent)
end

function ShopIcons.createTeam(parent: Instance): Frame
	return draw(TEAM, PEOPLE_SIZE, parent)
end

function ShopIcons.createSmg(parent: Instance): Frame
	return draw(SMG, SMG_SIZE, parent)
end

function ShopIcons.createSyringe(parent: Instance): Frame
	return draw(SYRINGE, SYRINGE_SIZE, parent)
end

function ShopIcons.createDirtCubes(parent: Instance): Frame
	return draw(DIRT, DIRT_SIZE, parent)
end

function ShopIcons.createShovel(parent: Instance): Frame
	return draw(SHOVEL_AND_DIRT, DIRT_SIZE, parent)
end

return table.freeze(ShopIcons)
