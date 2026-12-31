--!strict
-- Conteúdo da loja: o destaque da Ração, a explicação dela, a seção do Self-revive e a de passes.
-- Só o Self-revive tem compra: tocar em um card só o faz reagir. Devolve as peças que o
-- ShopAnimations anima e os botões que o ShopPanel atualiza.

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

-- Um pacote à venda: com preço, o botão; sem ele, o "Coming soon" no mesmo lugar
export type Offer = {
	productKey: string,
	buyButton: TextButton,
	comingSoon: Frame,
}

export type Content = {
	blocks: { Block }, -- na ordem de entrada
	highlight: GuiObject, -- o "x2"
	icons: { GuiObject },
	offers: { Offer },
	shine: Frame,
	shineGradient: UIGradient,
}

type Featured = {
	block: Block,
	highlight: GuiObject,
	icon: GuiObject,
	shine: Frame,
	shineGradient: UIGradient,
}

local ShopContent = {}

-- Altura de todos os blocos com os vãos e a folga; abaixo disso a aba rola
function ShopContent.getHeight(): number
	return ShopConfig.FeaturedHeight
		+ ShopConfig.DescriptionHeight
		+ (ShopConfig.SectionTitleHeight + ShopConfig.CardHeight) * 2
		+ ShopConfig.ContentGap * 5
		+ ShopConfig.ContentPadding * 2
end

local function createText(text: string, font: Font, textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.FontFace = font
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = ShopConfig.TextStrokeTransparency

	return label
end

local function createBlock(order: number, height: number, parent: Instance): Block
	local slot = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	slot.LayoutOrder = order
	slot.Size = UDim2.new(1, 0, 0, height)

	local body = SettingsElements.createFrame(ui.BodyColor, 1, slot)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(1, 1)

	local scale = Instance.new("UIScale")
	scale.Parent = body

	return { body = body, height = height, scale = scale }
end

-- Cobre o card inteiro, inclusive o "Coming soon"
local function createHitbox(parent: Instance): TextButton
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

-- Ocupa o lugar do botão de compra, apagado e sem ação
local function createComingSoon(parent: Instance): Frame
	local button = SettingsElements.createCard(ui.DisabledButtonColor, parent)
	button.Name = "ComingSoon"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.ZIndex = 2

	local label = createText(texts.ComingSoon, menu.TitleFont, ShopConfig.ButtonTextSize, button)
	label.Size = UDim2.fromScale(1, 1)

	return button
end

-- A faixa do brilho é um gradiente de transparência, deslocado pelo ShopAnimations
local function createShine(parent: Instance): (Frame, UIGradient)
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

	return shine, gradient
end

-- "XP x1 →" e, ao lado, o "x2" em um espaço fixo, para pulsar sem empurrar o texto
local function createRate(parent: Instance): TextLabel
	local row = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	row.AnchorPoint = Vector2.new(0, 1)
	row.Position = UDim2.new(0, 0, 1, -ShopConfig.CardInset)
	row.Size = UDim2.new(1, 0, 0, ShopConfig.FeaturedRateHeight)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, ShopConfig.FeaturedRateGap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row

	local from = createText(texts.RationFrom, menu.TitleFont, ShopConfig.FeaturedRateTextSize, row)
	from.LayoutOrder = 1
	from.AutomaticSize = Enum.AutomaticSize.X
	from.Size = UDim2.fromScale(0, 1)

	local holder = SettingsElements.createFrame(ui.BodyColor, 1, row)
	holder.LayoutOrder = 2
	holder.Size = UDim2.new(0, ShopConfig.FeaturedHighlightWidth, 1, 0)

	local highlight =
		createText(texts.RationTo, menu.TitleFont, ShopConfig.FeaturedHighlightTextSize, holder)
	highlight.AnchorPoint = Vector2.new(0.5, 0.5)
	highlight.Position = UDim2.fromScale(0.5, 0.5)
	highlight.Size = UDim2.fromScale(1, 1)
	highlight.TextColor3 = ShopConfig.FeaturedHighlightColor

	return highlight
end

local function createFeaturedCard(parent: Instance): Frame
	local featured = SettingsElements.createCard(ShopConfig.FeaturedBaseColor, parent)
	featured.Name = "Ration"
	featured.Size = UDim2.fromScale(1, 1)

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ShopConfig.FeaturedEdgeColor),
		ColorSequenceKeypoint.new(0.5, ShopConfig.FeaturedCenterColor),
		ColorSequenceKeypoint.new(1, ShopConfig.FeaturedEdgeColor),
	})
	gradient.Parent = featured

	return featured
end

local function createFeatured(parent: Instance): Featured
	local block = createBlock(1, ShopConfig.FeaturedHeight, parent)
	local featured = createFeaturedCard(block.body)
	local shine, shineGradient = createShine(featured)

	local sideInset = ShopConfig.SideInset
	local iconSize = ShopConfig.FeaturedIconSize
	local icon = ShopIcons.createRation(featured)
	icon.Position = UDim2.new(0, sideInset + iconSize / 2, 0.5, 0)
	icon.ZIndex = 2

	local left = sideInset + iconSize
	local right = sideInset * 2 + ShopConfig.FeaturedButtonWidth
	local middle = SettingsElements.createFrame(ui.BodyColor, 1, featured)
	middle.Position = UDim2.fromOffset(left, 0)
	middle.Size = UDim2.new(1, -left - right, 1, 0)
	middle.ZIndex = 2

	local title =
		createText(texts.RationTitle, menu.TitleFont, ShopConfig.FeaturedTitleTextSize, middle)
	title.Position = UDim2.fromOffset(0, ShopConfig.FeaturedTitleTop)
	title.Size = UDim2.new(1, 0, 0, ShopConfig.FeaturedTitleTextSize)
	local highlight = createRate(middle)

	local button = createComingSoon(featured)
	button.Position = UDim2.new(1, -sideInset, 0.5, 0)
	button.Size = UDim2.fromOffset(ShopConfig.FeaturedButtonWidth, ShopConfig.ButtonHeight)
	block.hitbox = createHitbox(block.body)

	return {
		block = block,
		highlight = highlight,
		icon = icon,
		shine = shine,
		shineGradient = shineGradient,
	}
end

local function createDescription(parent: Instance): Block
	local block = createBlock(2, ShopConfig.DescriptionHeight, parent)
	local size = ShopConfig.DescriptionTextSize
	local label = createText(texts.RationDescription, menu.Font, size, block.body)
	label.Size = UDim2.fromScale(1, 1)

	return block
end

local function createSectionTitle(order: number, text: string, parent: Instance): Block
	local block = createBlock(order, ShopConfig.SectionTitleHeight, parent)
	local size = ShopConfig.SectionTitleTextSize
	local label = createText(text, menu.TitleFont, size, block.body)
	label.Size = UDim2.fromScale(1, 1)

	return block
end

local function createPreview(
	size: Vector2,
	createIcon: (parent: Instance) -> Frame,
	parent: Instance
): GuiObject
	local preview = SettingsElements.createFrame(ui.PreviewColor, 0, parent)
	preview.AnchorPoint = Vector2.new(0, 0.5)
	preview.Position = UDim2.new(0, ShopConfig.CardInset, 0.5, 0)
	preview.Size = UDim2.fromOffset(size.X, size.Y)
	SettingsElements.addCorner(preview)

	local icon = createIcon(preview)
	icon.Position = UDim2.fromScale(0.5, 0.5)

	return icon
end

-- Por cima do hitbox do card, para o toque nele ser só da compra
local function createBuyButton(parent: Instance): TextButton
	local button = SettingsElements.createButton("", parent)
	button.Name = "Buy"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.BackgroundColor3 = ui.DeployColor
	button.TextSize = ShopConfig.ButtonTextSize
	button.Visible = false
	button.ZIndex = 6

	return button
end

local function createOffer(
	settings: { ProductKey: string, Name: string },
	parent: Instance
): (Block, GuiObject, Offer)
	local block = createBlock(1, ShopConfig.CardHeight, parent)
	local card = SettingsElements.createCard(ui.CardColor, block.body)
	card.Name = settings.ProductKey
	card.Size = UDim2.fromScale(1, 1)
	local previewSize = ShopConfig.OfferPreviewSize
	local icon = createPreview(previewSize, ShopIcons.createSyringe, card)

	local left = ShopConfig.CardInset + previewSize.X + ShopConfig.SideInset
	local right = ShopConfig.CardInset * 2 + ShopConfig.FeaturedButtonWidth
	local name = createText(settings.Name, menu.TitleFont, ShopConfig.OfferNameTextSize, card)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Position = UDim2.fromOffset(left, 0)
	name.Size = UDim2.new(1, -left - right, 1, 0)

	local comingSoon = createComingSoon(card)
	local buyButton = createBuyButton(block.body)
	for _, button in { comingSoon, buyButton } :: { GuiObject } do
		button.Position = UDim2.new(1, -ShopConfig.CardInset, 0.5, 0)
		button.Size = UDim2.fromOffset(ShopConfig.FeaturedButtonWidth, ShopConfig.ButtonHeight)
	end
	block.hitbox = createHitbox(block.body)

	return block,
		icon,
		{ productKey = settings.ProductKey, buyButton = buyButton, comingSoon = comingSoon }
end

-- Os cards lado a lado, em metades iguais da linha. Cada um é um bloco, com a própria animação
local function createOffers(order: number, parent: Instance): ({ Block }, { GuiObject }, { Offer })
	local row = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, ShopConfig.CardHeight)

	local blocks: { Block } = {}
	local icons: { GuiObject } = {}
	local offers: { Offer } = {}
	local count = #ShopConfig.SelfReviveOffers
	local gap = ShopConfig.OfferGap
	for index, settings in ShopConfig.SelfReviveOffers do
		local cell = SettingsElements.createFrame(ui.BodyColor, 1, row)
		cell.Position = UDim2.new((index - 1) / count, (index - 1) * gap / count, 0, 0)
		cell.Size = UDim2.new(1 / count, -gap * (count - 1) / count, 1, 0)
		blocks[index], icons[index], offers[index] = createOffer(settings, cell)
	end

	return blocks, icons, offers
end

local function createCardTexts(card: Instance)
	local left = ShopConfig.CardInset + ShopConfig.CardPreviewSize.X + ShopConfig.SideInset
	local right = ShopConfig.CardInset * 2 + ShopConfig.FeaturedButtonWidth
	local nameHeight = ShopConfig.CardNameHeight
	local detailHeight = ShopConfig.CardDetailHeight
	local top = (ShopConfig.CardHeight - nameHeight - detailHeight) / 2

	local name = createText(texts.StarterPackName, menu.Font, ShopConfig.CardNameTextSize, card)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Position = UDim2.fromOffset(left, top)
	name.Size = UDim2.new(1, -left - right, 0, nameHeight)

	local detail =
		createText(texts.StarterPackDetail, menu.Font, ShopConfig.CardDetailTextSize, card)
	detail.TextXAlignment = Enum.TextXAlignment.Left
	detail.TextColor3 = ui.MutedTextColor
	detail.Position = UDim2.fromOffset(left, top + nameHeight)
	detail.Size = UDim2.new(1, -left - right, 0, detailHeight)
end

-- Card largo e baixo: miniatura, nome e, à direita, o lugar da compra. Devolve também a miniatura
local function createStarterPack(parent: Instance): (Block, GuiObject)
	local block = createBlock(6, ShopConfig.CardHeight, parent)
	local card = SettingsElements.createCard(ui.CardColor, block.body)
	card.Name = "StarterPack"
	card.Size = UDim2.fromScale(1, 1)
	local icon = createPreview(ShopConfig.CardPreviewSize, ShopIcons.createSmg, card)
	createCardTexts(card)

	local button = createComingSoon(card)
	button.Position = UDim2.new(1, -ShopConfig.CardInset, 0.5, 0)
	button.Size = UDim2.fromOffset(ShopConfig.FeaturedButtonWidth, ShopConfig.ButtonHeight)
	block.hitbox = createHitbox(block.body)

	return block, icon
end

-- O parent organiza os blocos pela LayoutOrder
function ShopContent.create(parent: Instance): Content
	local featured = createFeatured(parent)
	local description = createDescription(parent)
	local reviveTitle = createSectionTitle(3, texts.SelfReviveTitle, parent)
	local offerBlocks, offerIcons, offers = createOffers(4, parent)
	local passesTitle = createSectionTitle(5, texts.PassesTitle, parent)
	local starterPack, starterPackIcon = createStarterPack(parent)

	local blocks = { featured.block, description, reviveTitle }
	table.move(offerBlocks, 1, #offerBlocks, #blocks + 1, blocks)
	table.insert(blocks, passesTitle)
	table.insert(blocks, starterPack)
	local icons = { featured.icon, starterPackIcon }
	table.move(offerIcons, 1, #offerIcons, #icons + 1, icons)

	return {
		blocks = blocks,
		highlight = featured.highlight,
		icons = icons,
		offers = offers,
		shine = featured.shine,
		shineGradient = featured.shineGradient,
	}
end

return table.freeze(ShopContent)
