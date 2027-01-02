--!strict
-- Bloco de um 2x XP no mosaico da loja (o pessoal ou o do time): o ícone sobre um quadrado colorido,
-- o título, para quem vale e por quanto tempo, e o botão à direita.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopTileParts = require(script.Parent.ShopTileParts)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local mosaic = ShopConfig.Mosaic

local TITLE_LEFT = mosaic.Inset * 2 + mosaic.BoostIconSize
-- À direita dos textos ficam o vão e o botão
local TEXT_RIGHT = mosaic.Inset + mosaic.BoostButtonWidth + mosaic.Gap

export type Options = {
	width: number,
	productKey: string,
	title: string,
	detail: string, -- duas linhas
	iconColor: Color3, -- do quadrado atrás do ícone
	createIcon: (parent: Instance) -> Frame,
	hasShine: boolean?,
}

export type BoostTile = {
	block: ShopContent.Block,
	icon: GuiObject,
	offer: ShopContent.Offer,
	shine: ShopContent.Shine?,
}

local ShopBoostTile = {}

-- top: no bloco de altura mínima
local function getPosition(left: number, top: number): UDim2
	return ShopTileParts.getCenteredPosition(left, top, mosaic.BoostHeight)
end

local function createIcon(options: Options, card: Frame): GuiObject
	local box = SettingsElements.createCard(options.iconColor, card)
	box.Name = "IconBox"
	box.Position = getPosition(mosaic.Inset, mosaic.BoostTop)
	box.Size = UDim2.fromOffset(mosaic.BoostIconSize, mosaic.BoostIconSize)

	local icon = options.createIcon(box)
	ShopTileParts.placeIcon(icon, mosaic.BoostIconScale, UDim2.fromScale(0.5, 0.5))

	return icon
end

local function createTexts(options: Options, card: Frame)
	local titleWidth = options.width - TITLE_LEFT - TEXT_RIGHT
	LoadoutElements.createText({
		text = options.title,
		textSize = ShopTileParts.fitTextSize(options.title, mosaic.BoostTitleTextSize, titleWidth),
		position = getPosition(TITLE_LEFT, mosaic.BoostTop),
		size = UDim2.fromOffset(titleWidth, mosaic.BoostIconSize),
		isTitle = true,
	}, card)

	local detail = LoadoutElements.createText({
		text = options.detail,
		textSize = mosaic.DetailTextSize,
		position = getPosition(mosaic.Inset, mosaic.BoostDetailTop),
		size = UDim2.new(1, -(mosaic.Inset + TEXT_RIGHT), 0, mosaic.BoostDetailHeight),
		color = ui.MutedTextColor,
	}, card)
	detail.TextYAlignment = Enum.TextYAlignment.Top
	detail.TextTruncate = Enum.TextTruncate.None
end

function ShopBoostTile.create(options: Options, cell: Frame): BoostTile
	local block = ShopContent.createBlock(cell, mosaic.BoostHeight)
	local card = TileElements.createTile(block.body)
	card.Name = options.productKey
	card.Size = UDim2.fromScale(1, 1)
	-- Antes do resto, para passar por baixo dos textos
	local shine = if options.hasShine then ShopContent.createShine(card) else nil

	local icon = createIcon(options, card)
	createTexts(options, card)

	local buyButton, comingSoon = ShopTileParts.createOfferButtons({
		block = block,
		card = card,
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -mosaic.Inset, 0.5, 0),
		width = mosaic.BoostButtonWidth,
		isHighlighted = true,
	})
	block.hitbox = ShopContent.createHitbox(block.body)

	return {
		block = block,
		icon = icon,
		offer = { productKey = options.productKey, buyButton = buyButton, comingSoon = comingSoon },
		shine = shine,
	}
end

return table.freeze(ShopBoostTile)
