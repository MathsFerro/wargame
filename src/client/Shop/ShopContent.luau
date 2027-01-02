--!strict
-- Peças dos cards da loja que a aba e o menu de compra da tela de morte têm em comum: os tipos do que
-- se anima e se atualiza, o bloco que entra na tela, a área de toque, o brilho e os cards do
-- Self-revive no formato da tela de morte. Tocar em um card só o faz reagir: a compra é só no botão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopIcons = require(script.Parent.ShopIcons)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local texts = ShopConfig.Texts
local animation = ShopConfig.Animation

export type Block = {
	body: Frame, -- o que se move; o lugar dele na lista fica parado
	height: number,
	scale: UIScale,
	hitbox: TextButton?, -- só os cards reagem ao toque
}

-- Um selo que chama atenção
export type Badge = {
	frame: Frame,
	label: TextLabel,
	scale: UIScale, -- pulsa
}

-- A faixa clara que atravessa um destaque
export type Shine = {
	frame: Frame,
	gradient: UIGradient,
}

-- O selo de economia de um pacote sobre outro de menor quantidade
export type Saving = {
	badge: Badge,
	shine: Shine,
	comparedKey: string,
}

-- Um pacote à venda: com preço, o botão; sem ele, o "Coming soon" no mesmo lugar
export type Offer = {
	productKey: string,
	buyButton: TextButton,
	comingSoon: Frame,
	saving: Saving?,
	balance: TextLabel?, -- quantos o jogador já tem
}

-- De um Game Pass: um só dos três aparece por vez
export type PassButtons = {
	buyButton: TextButton,
	comingSoon: Frame,
	owned: Frame,
}

-- O que o ShopAnimations anima
export type Animated = {
	blocks: { Block }, -- na ordem de entrada
	icons: { GuiObject },
	badges: { Badge },
	shines: { Shine },
	glowBorder: UIStroke?, -- o contorno que pulsa, do VIP
}

-- Os cards do Self-revive, com o que se anima neles
export type ReviveCards = {
	blocks: { Block },
	icons: { GuiObject },
	badges: { Badge },
	shines: { Shine },
	offers: { Offer },
}

type ReviveSettings = {
	ProductKey: string,
	Name: string,
	Detail: string,
	ComparedTo: string?,
}

type TileParts = {
	block: Block,
	card: Frame,
	icon: GuiObject,
	balance: TextLabel,
}

local ShopContent = {}

local function createText(text: string, font: Font, textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.FontFace = font
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = ShopConfig.TextStrokeTransparency

	return label
end

-- Ocupa a célula inteira. height: a altura de desenho do bloco, de onde a entrada calcula o quanto
-- ele sobe ao crescer
function ShopContent.createBlock(parent: Instance, height: number): Block
	local body = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(1, 1)

	local scale = Instance.new("UIScale")
	scale.Parent = body

	return { body = body, height = height, scale = scale }
end

-- Cobre o card inteiro, inclusive o "Coming soon"
function ShopContent.createHitbox(parent: Instance): TextButton
	local hitbox = Instance.new("TextButton")
	hitbox.Name = "Hitbox"
	hitbox.Size = UDim2.fromScale(1, 1)
	hitbox.BackgroundTransparency = 1
	hitbox.Selectable = false
	hitbox.Text = ""
	hitbox.ZIndex = 5
	hitbox.Parent = parent

	return hitbox
end

-- Ocupa o lugar do botão de compra, sem ação
local function createStatus(name: string, text: string, color: Color3, parent: Instance): Frame
	local button = SettingsElements.createCard(color, parent)
	button.Name = name
	button.ZIndex = 2

	local label = createText(text, menu.TitleFont, ShopConfig.ButtonTextSize, button)
	label.Size = UDim2.fromScale(1, 1)

	return button
end

local function createComingSoon(parent: Instance): Frame
	return createStatus("ComingSoon", texts.ComingSoon, ui.DisabledButtonColor, parent)
end

-- A faixa do brilho é um gradiente de transparência, deslocado pelo ShopAnimations
function ShopContent.createShine(parent: Instance): Shine
	local shine = SettingsElements.createFrame(animation.ShineColor, 0, parent)
	shine.Name = "Shine"
	shine.Size = UDim2.fromScale(1, 1)
	shine.ZIndex = 1
	shine.Visible = false
	SettingsElements.addCorner(shine)

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = animation.ShineRotation
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5 - animation.ShineWidth, 1),
		NumberSequenceKeypoint.new(0.5, animation.ShineTransparency),
		NumberSequenceKeypoint.new(0.5 + animation.ShineWidth, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = shine

	return { frame = shine, gradient = gradient }
end

-- Por cima do hitbox do card, para o toque nele ser só da compra
local function createBuyButton(parent: Instance): TextButton
	local button = SettingsElements.createButton("", parent)
	button.Name = "Buy"
	button.BackgroundColor3 = ui.DeployColor
	button.TextSize = ShopConfig.ButtonTextSize
	button.Visible = false
	button.ZIndex = 6

	return button
end

-- O texto vem do ShopOffers
local function createBalance(top: number, height: number, parent: Instance): TextLabel
	local label = createText("", menu.Font, ShopConfig.BalanceTextSize, parent)
	label.Name = "Balance"
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = ui.HighlightButtonColor
	label.Position = UDim2.fromOffset(0, top)
	label.Size = UDim2.new(1, 0, 0, height)

	return label
end

-- O título e, abaixo, a explicação e o saldo, juntos no meio da altura, à direita do ícone
local function createTileTexts(settings: ReviveSettings, area: Instance): TextLabel
	local left = ShopConfig.TileInset + ShopConfig.TileIconWidth
	local titleHeight = ShopConfig.TileTitleHeight
	local textsHeight = titleHeight + ShopConfig.ReviveDetailHeight
	local column = SettingsElements.createFrame(ui.BodyColor, 1, area)
	column.AnchorPoint = Vector2.new(0, 0.5)
	column.Position = UDim2.new(0, left, 0.5, 0)
	column.Size = UDim2.new(1, -left, 0, textsHeight + ShopConfig.BalanceHeight)

	local title = createText(settings.Name, menu.TitleFont, ShopConfig.TileTitleTextSize, column)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Size = UDim2.new(1, 0, 0, titleHeight)

	local detail = createText(settings.Detail, menu.Font, ShopConfig.TileDetailTextSize, column)
	detail.TextXAlignment = Enum.TextXAlignment.Left
	detail.TextColor3 = ui.MutedTextColor
	detail.TextWrapped = true
	detail.Position = UDim2.fromOffset(0, titleHeight)
	detail.Size = UDim2.new(1, 0, 0, ShopConfig.ReviveDetailHeight)

	return createBalance(textsHeight, ShopConfig.BalanceHeight, column)
end

-- Card com a seringa e os textos em cima; o lugar da compra fica embaixo
local function createTile(settings: ReviveSettings, parent: Instance): TileParts
	local block = ShopContent.createBlock(parent, ShopConfig.MinTileHeight)
	local card = SettingsElements.createCard(ui.CardColor, block.body)
	card.Name = settings.ProductKey
	card.Size = UDim2.fromScale(1, 1)

	-- Tudo que fica acima do botão
	local area = SettingsElements.createFrame(ui.BodyColor, 1, card)
	area.Position = UDim2.fromOffset(ShopConfig.TileInset, ShopConfig.TileInset)
	area.Size = UDim2.new(
		1,
		-ShopConfig.TileInset * 2,
		1,
		-ShopConfig.ButtonHeight - ShopConfig.TileInset * 3
	)
	area.ZIndex = 2

	local icon = ShopIcons.createSyringe(area)
	local iconScale = Instance.new("UIScale")
	iconScale.Scale = ShopConfig.SyringeIconScale
	iconScale.Parent = icon
	icon.Position = UDim2.new(0, ShopConfig.TileIconWidth / 2, 0.5, 0)

	local balance = createTileTexts(settings, area)
	block.hitbox = ShopContent.createHitbox(block.body)

	return { block = block, card = card, icon = icon, balance = balance }
end

-- Botão ou aviso, na largura toda, na base do card
local function placeButton(button: GuiObject)
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -ShopConfig.TileInset)
	button.Size = UDim2.new(1, -ShopConfig.TileInset * 2, 0, ShopConfig.ButtonHeight)
end

local function createOffer(productKey: string, parts: TileParts): Offer
	local comingSoon = createComingSoon(parts.card)
	-- No body, e não no card, para ficar por cima do hitbox
	local buyButton = createBuyButton(parts.block.body)
	placeButton(comingSoon)
	placeButton(buyButton)

	return { productKey = productKey, buyButton = buyButton, comingSoon = comingSoon }
end

-- À direita dos textos, no meio da altura acima do botão. No body, para acompanhar a animação do card,
-- e acima do hitbox
local function createSaving(comparedKey: string, parent: Instance): Saving
	local size = ShopConfig.SavingBadgeSize
	local frame = SettingsElements.createCard(ui.BadgeColor, parent)
	frame.Name = "Saving"
	-- Ancorado no centro, para o pulso crescer por igual para os lados
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(
		1,
		-ShopConfig.BadgeInset - size.X / 2,
		0.5,
		-(ShopConfig.ButtonHeight + ShopConfig.TileInset) / 2
	)
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.Visible = false
	frame.ZIndex = 7

	local shine = ShopContent.createShine(frame)

	local titleHeight = ShopConfig.SavingTitleHeight
	local title =
		createText(texts.SavingTitle, menu.TitleFont, ShopConfig.SavingTitleTextSize, frame)
	title.Size = UDim2.new(1, 0, 0, titleHeight)
	title.ZIndex = 2

	local label = createText("", menu.TitleFont, ShopConfig.SavingPercentTextSize, frame)
	label.Position = UDim2.fromOffset(0, titleHeight)
	label.Size = UDim2.new(1, 0, 1, -titleHeight)
	label.TextColor3 = ui.HighlightButtonColor
	label.ZIndex = 2

	local scale = Instance.new("UIScale")
	scale.Parent = frame

	return {
		badge = { frame = frame, label = label, scale = scale },
		shine = shine,
		comparedKey = comparedKey,
	}
end

local function createRevive(settings: ReviveSettings, parent: Instance): (TileParts, Offer)
	local parts = createTile(settings, parent)
	local offer = createOffer(settings.ProductKey, parts)
	offer.balance = parts.balance
	if settings.ComparedTo then
		offer.saving = createSaving(settings.ComparedTo, parts.block.body)
	end

	return parts, offer
end

-- Os cards do Self-revive do menu de compra da tela de morte, um por célula, na ordem do ShopConfig
function ShopContent.createReviveCards(cells: { Frame }): ReviveCards
	local cards: ReviveCards = { blocks = {}, icons = {}, badges = {}, shines = {}, offers = {} }
	for index, settings in ShopConfig.SelfReviveOffers do
		local revive, offer = createRevive(settings, cells[index])
		table.insert(cards.blocks, revive.block)
		table.insert(cards.icons, revive.icon)
		table.insert(cards.offers, offer)
		if offer.saving then
			table.insert(cards.badges, offer.saving.badge)
			table.insert(cards.shines, offer.saving.shine)
		end
	end

	return cards
end

return table.freeze(ShopContent)
