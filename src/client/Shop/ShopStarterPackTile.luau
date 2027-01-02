--!strict
-- Bloco do Starter Pack no mosaico da loja: a Vector, o título com o selo de economia ao lado, o
-- que vem no pacote em uma linha, o preço riscado dos itens separados e o botão à direita.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopIcons = require(script.Parent.ShopIcons)
local ShopTileParts = require(script.Parent.ShopTileParts)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local mosaic = ShopConfig.Mosaic
local texts = ShopConfig.Texts

local TEXT_LEFT = mosaic.Inset + mosaic.StarterPackIconWidth
-- À direita dos textos ficam o vão e o botão
local TEXT_RIGHT = mosaic.Inset + mosaic.StarterPackButtonWidth + mosaic.Gap
local TITLE_WIDTH = math.ceil(
	(utf8.len(texts.StarterPackName) or #texts.StarterPackName)
		* ui.FontCharacterWidth
		* mosaic.StarterPackTitleTextSize
)
-- O selo tem a largura da maior economia que pode mostrar
local WIDEST_SAVING = (string.gsub(texts.Saving, "{percent}", "99"))

export type StarterPackTile = {
	block: ShopContent.Block,
	icon: GuiObject,
	badge: ShopContent.Badge,
	separatePrice: TextLabel, -- o texto, com o preço somado, vem do ShopPanel
	buttons: ShopContent.PassButtons,
}

local ShopStarterPackTile = {}

-- top: no bloco de altura mínima
local function getPosition(left: number, top: number): UDim2
	return ShopTileParts.getCenteredPosition(left, top, mosaic.StarterPackHeight)
end

local function createTexts(textWidth: number, card: Frame)
	local title = LoadoutElements.createText({
		text = texts.StarterPackName,
		textSize = mosaic.StarterPackTitleTextSize,
		position = getPosition(TEXT_LEFT, mosaic.StarterPackTitleTop),
		size = UDim2.fromOffset(TITLE_WIDTH, mosaic.StarterPackTitleHeight),
		isTitle = true,
	}, card)
	title.TextTruncate = Enum.TextTruncate.None

	local detail = texts.StarterPackDetail
	LoadoutElements.createText({
		text = detail,
		textSize = ShopTileParts.fitTextSize(detail, mosaic.StarterPackDetailTextSize, textWidth),
		position = getPosition(TEXT_LEFT, mosaic.StarterPackDetailTop),
		size = UDim2.fromOffset(textWidth, mosaic.StarterPackDetailHeight),
	}, card)
end

local function createSeparatePrice(textWidth: number, card: Frame): TextLabel
	local widest = (string.gsub(texts.SeparatePrice, "{price}", "999"))
	local shown = (string.gsub(widest, "<.->", ""))
	local label = LoadoutElements.createText({
		text = "",
		textSize = ShopTileParts.fitTextSize(shown, mosaic.StarterPackPriceTextSize, textWidth),
		position = getPosition(TEXT_LEFT, mosaic.StarterPackPriceTop),
		size = UDim2.fromOffset(textWidth, mosaic.StarterPackPriceHeight),
	}, card)
	label.RichText = true
	label.Visible = false

	return label
end

-- Logo depois do título, na altura dele. O texto, com a economia calculada, vem do ShopPanel
local function createBadge(block: ShopContent.Block): ShopContent.Badge
	local badge = ShopTileParts.createBadge("", block)
	local width = ShopTileParts.getBadgeWidth(WIDEST_SAVING)
	local left = TEXT_LEFT + TITLE_WIDTH + mosaic.Gap
	local centerY = mosaic.StarterPackTitleTop + mosaic.StarterPackTitleHeight / 2
	badge.frame.Position = getPosition(left + width / 2, centerY)
	badge.frame.Size = UDim2.fromOffset(width, mosaic.BadgeHeight)
	badge.frame.Visible = false

	return badge
end

function ShopStarterPackTile.create(width: number, cell: Frame): StarterPackTile
	local block = ShopContent.createBlock(cell, mosaic.StarterPackHeight)
	local card = ShopTileParts.createCard("StarterPack", ShopConfig.StarterPackColor, block)

	local icon = ShopIcons.createSmg(card)
	ShopTileParts.placeIcon(
		icon,
		mosaic.StarterPackIconScale,
		UDim2.new(0, mosaic.Inset + mosaic.StarterPackIconWidth / 2, 0.5, 0)
	)
	local textWidth = width - TEXT_LEFT - TEXT_RIGHT
	createTexts(textWidth, card)
	local separatePrice = createSeparatePrice(textWidth, card)

	local buttons = ShopTileParts.createPassButtons({
		block = block,
		card = card,
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -mosaic.Inset, 0.5, 0),
		width = mosaic.StarterPackButtonWidth,
		isHighlighted = true,
	})
	block.hitbox = ShopContent.createHitbox(block.body)

	return {
		block = block,
		icon = icon,
		badge = createBadge(block),
		separatePrice = separatePrice,
		buttons = buttons,
	}
end

return table.freeze(ShopStarterPackTile)
