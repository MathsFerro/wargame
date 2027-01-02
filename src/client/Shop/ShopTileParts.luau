--!strict
-- Peças dos blocos do mosaico da loja: o card, o lugar da compra (botão com o preço, "Coming soon"
-- e "Owned"), o selo vermelho e o ícone em escala.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local mosaic = ShopConfig.Mosaic
local texts = ShopConfig.Texts

local BADGE_ZINDEX = 7 -- acima do botão de compra

-- Onde fica o lugar da compra de um bloco
export type Placement = {
	block: ShopContent.Block,
	card: Frame,
	anchor: Vector2,
	position: UDim2,
	width: number,
	isHighlighted: boolean?, -- amarelo, nos destaques
}

local ShopTileParts = {}

-- O maior tamanho, até maxTextSize, em que o texto cabe na largura, sem passar do mínimo legível
function ShopTileParts.fitTextSize(text: string, maxTextSize: number, width: number): number
	local fitting = SettingsElements.getFittingTextSize(text, maxTextSize, width)

	return math.max(mosaic.MinTextSize, fitting)
end

-- Enche o bloco. Devolve também o contorno, para os destaques o mudarem
function ShopTileParts.createCard(
	name: string,
	color: Color3,
	block: ShopContent.Block
): (Frame, UIStroke)
	local card = SettingsElements.createFrame(color, 0, block.body)
	card.Name = name
	card.Size = UDim2.fromScale(1, 1)
	SettingsElements.addCorner(card)

	return card, SettingsElements.addBorder(ui.BorderColor, card)
end

-- Ícone do ShopIcons, que nasce com a âncora no centro, reduzido para caber no bloco
function ShopTileParts.placeIcon(icon: GuiObject, scale: number, position: UDim2)
	local iconScale = Instance.new("UIScale")
	iconScale.Scale = scale
	iconScale.Parent = icon
	icon.Position = position
end

-- Onde algo a top do alto fica em um bloco que pode passar da altura mínima: o que passar sobra por
-- igual em cima e embaixo
function ShopTileParts.getCenteredPosition(left: number, top: number, minHeight: number): UDim2
	return UDim2.new(0, left, 0.5, top - minHeight / 2)
end

local function place(object: GuiObject, placement: Placement)
	object.AnchorPoint = placement.anchor
	object.Position = placement.position
	object.Size = UDim2.fromOffset(placement.width, mosaic.ButtonHeight)
end

-- Ocupa o lugar do botão de compra, sem ação
local function createStatus(text: string, color: Color3, placement: Placement): (Frame, UIStroke)
	local status = SettingsElements.createFrame(color, 0, placement.card)
	SettingsElements.addCorner(status)
	local border = SettingsElements.addBorder(ui.BorderColor, status)
	place(status, placement)

	local textWidth = placement.width - mosaic.Inset * 2
	local label = LoadoutElements.createText({
		text = text,
		textSize = ShopTileParts.fitTextSize(text, mosaic.ButtonTextSize, textWidth),
		position = UDim2.new(),
		size = UDim2.fromScale(1, 1),
		isTitle = true,
	}, status)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return status, border
end

-- No body, e não no card, para ficar por cima da área de toque do bloco: o toque nele é só da compra.
-- O texto, com o preço lido do Roblox, é de quem atualiza o bloco
local function createBuyButton(placement: Placement): TextButton
	local button = SettingsElements.createButton("", placement.block.body)
	button.Name = "Buy"
	button.BackgroundColor3 = if placement.isHighlighted
		then ui.HighlightButtonColor
		else ui.DeployColor
	if placement.isHighlighted then
		button.TextColor3 = ui.DarkTextColor
	end
	button.TextSize = mosaic.ButtonTextSize
	button.Visible = false
	button.ZIndex = 6
	place(button, placement)

	return button
end

-- De um Developer Product: o botão e, sem preço, o "Coming soon" no mesmo lugar
function ShopTileParts.createOfferButtons(placement: Placement): (TextButton, Frame)
	local comingSoon = createStatus(texts.ComingSoon, ui.DisabledButtonColor, placement)
	comingSoon.Name = "ComingSoon"

	return createBuyButton(placement), comingSoon
end

-- De um Game Pass: além dos dois, o "Owned", calmo e com o contorno verde de "já ativo"
function ShopTileParts.createPassButtons(placement: Placement): ShopContent.PassButtons
	local buyButton, comingSoon = ShopTileParts.createOfferButtons(placement)
	local owned, border = createStatus(texts.Owned, ui.CardColor, placement)
	owned.Name = "Owned"
	border.Color = ui.DeployColor

	return { buyButton = buyButton, comingSoon = comingSoon, owned = owned }
end

-- Largura de um selo de uma linha com o texto dado
function ShopTileParts.getBadgeWidth(text: string): number
	local characterCount = utf8.len(text) or #text
	local textWidth = characterCount * ui.FontCharacterWidth * mosaic.BadgeTextSize

	return math.ceil(textWidth) + mosaic.BadgePadding * 2
end

-- Selo vermelho que pulsa. Ancorado no centro, para crescer por igual para os lados; quem cria o
-- posiciona e dá o tamanho. No body, para acompanhar a animação do bloco
function ShopTileParts.createBadge(text: string, block: ShopContent.Block): ShopContent.Badge
	local frame = SettingsElements.createCard(ui.BadgeColor, block.body)
	frame.Name = "Badge"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.ZIndex = BADGE_ZINDEX

	local label = LoadoutElements.createText({
		text = text,
		textSize = mosaic.BadgeTextSize,
		position = UDim2.new(),
		size = UDim2.fromScale(1, 1),
		isTitle = true,
	}, frame)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.None

	local scale = Instance.new("UIScale")
	scale.Parent = frame

	return { frame = frame, label = label, scale = scale }
end

return table.freeze(ShopTileParts)
