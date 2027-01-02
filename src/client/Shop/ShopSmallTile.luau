--!strict
-- Bloco pequeno do mosaico da loja (terra em dobro, mais terra e os Self-revive): o ícone, o título
-- e uma linha de estado em cima do botão, que ocupa a largura do bloco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopTileParts = require(script.Parent.ShopTileParts)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local mosaic = ShopConfig.Mosaic
local texts = ShopConfig.Texts

local SAVING_ZINDEX = 7 -- acima do botão de compra

export type Options = {
	width: number,
	name: string,
	title: string,
	detail: string?, -- a linha de estado; sem ela, quem atualiza o bloco a escreve
	createIcon: (parent: Instance) -> Frame,
	iconScale: number,
	hasSaving: boolean?, -- o ícone vai para o lado, para caber o selo de economia
}

export type SmallTile = {
	block: ShopContent.Block,
	icon: GuiObject,
	detail: TextLabel,
	placement: ShopTileParts.Placement, -- onde fica o lugar da compra
}

local ShopSmallTile = {}

-- top: no bloco de altura mínima
local function getPosition(left: number, top: number): UDim2
	return ShopTileParts.getCenteredPosition(left, top, mosaic.SmallHeight)
end

-- Uma linha no centro da largura do bloco
local function createLine(options: LoadoutElements.TextOptions, card: Frame): TextLabel
	local label = LoadoutElements.createText(options, card)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createDetail(options: Options, card: Frame): TextLabel
	return createLine({
		text = options.detail,
		textSize = mosaic.DetailTextSize,
		position = getPosition(mosaic.Inset, mosaic.SmallDetailTop),
		size = UDim2.new(1, -mosaic.Inset * 2, 0, mosaic.SmallDetailHeight),
		color = menu.AccentColor,
	}, card)
end

function ShopSmallTile.create(options: Options, cell: Frame): SmallTile
	local block = ShopContent.createBlock(cell, mosaic.SmallHeight)
	local card = TileElements.createTile(block.body)
	card.Name = options.name
	card.Size = UDim2.fromScale(1, 1)

	local icon = options.createIcon(card)
	local iconX = if options.hasSaving
		then UDim.new(0, mosaic.SavingIconCenterX)
		else UDim.new(0.5, 0)
	ShopTileParts.placeIcon(
		icon,
		options.iconScale,
		UDim2.new(iconX, getPosition(0, mosaic.SmallIconCenterY).Y)
	)

	local textWidth = options.width - mosaic.Inset * 2
	createLine({
		text = options.title,
		textSize = ShopTileParts.fitTextSize(options.title, mosaic.SmallTitleTextSize, textWidth),
		position = getPosition(mosaic.Inset, mosaic.SmallTitleTop),
		size = UDim2.fromOffset(textWidth, mosaic.SmallTitleHeight),
		isTitle = true,
	}, card)
	block.hitbox = ShopContent.createHitbox(block.body)

	return {
		block = block,
		icon = icon,
		detail = createDetail(options, card),
		placement = {
			block = block,
			card = card,
			anchor = Vector2.new(0.5, 1),
			position = UDim2.new(0.5, 0, 1, -mosaic.Inset),
			width = textWidth,
		},
	}
end

-- Selo de economia de um pacote sobre outro, em duas linhas, no canto de cima à direita. A
-- porcentagem, calculada pelos preços do Roblox, vem do ShopOffers
function ShopSmallTile.createSaving(
	comparedKey: string,
	block: ShopContent.Block
): ShopContent.Saving
	local size = mosaic.SavingBadgeSize
	local inset = mosaic.SavingBadgeInset
	local frame = SettingsElements.createCard(ui.BadgeColor, block.body)
	frame.Name = "Saving"
	-- Ancorado no centro, para o pulso crescer por igual para os lados
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(1, -(inset + size.X / 2), 0, inset + size.Y / 2)
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.Visible = false
	frame.ZIndex = SAVING_ZINDEX
	local shine = ShopContent.createShine(frame)

	createLine({
		text = texts.SavingTitle,
		textSize = mosaic.BadgeTextSize,
		position = UDim2.new(),
		size = UDim2.fromScale(1, 0.5),
		isTitle = true,
	}, frame)
	local label = createLine({
		textSize = mosaic.BadgeTextSize,
		position = UDim2.fromScale(0, 0.5),
		size = UDim2.fromScale(1, 0.5),
		isTitle = true,
		color = ui.HighlightButtonColor,
	}, frame)

	local scale = Instance.new("UIScale")
	scale.Parent = frame

	return {
		badge = { frame = frame, label = label, scale = scale },
		shine = shine,
		comparedKey = comparedKey,
	}
end

return table.freeze(ShopSmallTile)
