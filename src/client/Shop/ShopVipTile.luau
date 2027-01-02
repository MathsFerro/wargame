--!strict
-- Bloco do VIP no mosaico da loja, o maior: degradê dourado, contorno grosso que pulsa, brilho, a
-- coroa, as vantagens uma por linha e o botão na largura toda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopIcons = require(script.Parent.ShopIcons)
local ShopTileParts = require(script.Parent.ShopTileParts)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

local mosaic = ShopConfig.Mosaic
local texts = ShopConfig.Texts

local INSET = mosaic.VipInset
local CROWN_SIZE = ShopConfig.VipCrownSize * mosaic.VipCrownScale
local TITLE_LEFT = INSET + CROWN_SIZE.X + INSET

export type VipTile = {
	block: ShopContent.Block,
	icon: GuiObject,
	badge: ShopContent.Badge,
	buttons: ShopContent.PassButtons,
	shine: ShopContent.Shine,
	border: UIStroke,
}

local ShopVipTile = {}

-- Das bordas para o meio
local function addGradient(card: Frame)
	local edgeColor = ShopConfig.VipEdgeColor
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, edgeColor),
		ColorSequenceKeypoint.new(0.5, ShopConfig.VipCenterColor),
		ColorSequenceKeypoint.new(1, edgeColor),
	})
	gradient.Parent = card
end

local function createTitle(card: Frame): TextLabel
	local title = LoadoutElements.createText({
		text = texts.VipName,
		textSize = mosaic.VipTitleTextSize,
		position = UDim2.fromOffset(TITLE_LEFT, INSET),
		size = UDim2.new(1, -(TITLE_LEFT + INSET), 0, mosaic.VipTitleHeight),
		isTitle = true,
		color = VipConfig.GoldColor,
	}, card)
	title.TextStrokeTransparency = ShopConfig.TextStrokeTransparency

	return title
end

-- Abaixo do título, alinhado à esquerda
local function createBadge(block: ShopContent.Block): ShopContent.Badge
	local badge = ShopTileParts.createBadge(texts.VipBadge, block)
	local width = ShopTileParts.getBadgeWidth(texts.VipBadge)
	local height = mosaic.VipBadgeHeight
	badge.frame.Position = UDim2.fromOffset(INSET + width / 2, mosaic.VipBadgeTop + height / 2)
	badge.frame.Size = UDim2.fromOffset(width, height)

	return badge
end

-- Uma vantagem por linha, em RichText, até o botão
local function createDetail(card: Frame)
	local top = mosaic.VipDetailTop
	local bottom = INSET + mosaic.ButtonHeight + mosaic.Gap
	local detail = LoadoutElements.createText({
		text = texts.VipDetail,
		textSize = mosaic.VipDetailTextSize,
		position = UDim2.fromOffset(INSET, top),
		size = UDim2.new(1, -INSET * 2, 1, -(top + bottom)),
	}, card)
	detail.RichText = true
	detail.LineHeight = mosaic.VipDetailLineHeight
	detail.TextYAlignment = Enum.TextYAlignment.Top
	detail.TextTruncate = Enum.TextTruncate.None
	detail.TextStrokeTransparency = ShopConfig.TextStrokeTransparency
end

function ShopVipTile.create(size: Vector2, cell: Frame): VipTile
	local block = ShopContent.createBlock(cell, size.Y)
	local card, border = ShopTileParts.createCard("Vip", ShopConfig.FeaturedBaseColor, block)
	addGradient(card)
	border.Color = VipConfig.GoldColor
	border.Thickness = mosaic.VipBorderThickness
	local shine = ShopContent.createShine(card)

	local crown = ShopIcons.createCrown(card)
	local crownCenter = Vector2.new(INSET + CROWN_SIZE.X / 2, INSET + mosaic.VipTitleHeight / 2)
	ShopTileParts.placeIcon(
		crown,
		mosaic.VipCrownScale,
		UDim2.fromOffset(crownCenter.X, crownCenter.Y)
	)
	createTitle(card)
	createDetail(card)

	local buttons = ShopTileParts.createPassButtons({
		block = block,
		card = card,
		anchor = Vector2.new(0.5, 1),
		position = UDim2.new(0.5, 0, 1, -INSET),
		width = size.X - INSET * 2,
		isHighlighted = true,
	})
	block.hitbox = ShopContent.createHitbox(block.body)

	return {
		block = block,
		icon = crown,
		badge = createBadge(block),
		buttons = buttons,
		shine = shine,
		border = border,
	}
end

return table.freeze(ShopVipTile)
