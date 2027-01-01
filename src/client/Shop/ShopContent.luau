--!strict
-- Conteúdo da loja, em cinco linhas: o VIP e o Starter Pack na largura toda, a terra em dobro ao
-- lado da capacidade de terra, o 2x XP pessoal ao lado do do time (a Ração) e os dois pacotes de
-- Self-revive embaixo. Tocar em um card só o faz reagir: a compra é só no botão. Devolve as peças que o
-- ShopAnimations anima e os botões que o ShopPanel atualiza.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopIcons = require(script.Parent.ShopIcons)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)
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

-- O selo de economia de um pacote sobre outro de menor quantidade
export type Saving = {
	badge: Frame,
	label: TextLabel,
	comparedKey: string,
}

-- Um pacote à venda: com preço, o botão; sem ele, o "Coming soon" no mesmo lugar
export type Offer = {
	productKey: string,
	buyButton: TextButton,
	comingSoon: Frame,
	saving: Saving?,
}

-- De um Game Pass: um só dos três aparece por vez
export type PassButtons = {
	buyButton: TextButton,
	comingSoon: Frame,
	owned: Frame,
}

-- O título e a explicação mudam a cada compra
export type DirtCapacity = {
	title: TextLabel,
	detail: TextLabel,
	buttons: PassButtons,
}

-- A faixa clara que atravessa um destaque
export type Shine = {
	frame: Frame,
	gradient: UIGradient,
}

-- O selo grande de um destaque
export type Badge = {
	frame: Frame,
	label: TextLabel,
	scale: UIScale, -- pulsa
}

export type Content = {
	vipBadge: Badge,
	starterPackBadge: Badge,
	blocks: { Block }, -- na ordem de entrada
	icons: { GuiObject },
	offers: { Offer },
	vip: PassButtons,
	starterPack: PassButtons,
	dirtCapacity: DirtCapacity,
	doubleDirt: PassButtons,
	shines: { Shine },
	vipBorder: UIStroke,
}

type Tile = {
	name: string,
	title: string,
	detail: string,
	color: Color3,
	createIcon: (parent: Instance) -> Frame,
	iconScale: number,
	-- Sem eles, as medidas dos cards comuns
	height: number?,
	iconWidth: number?,
	titleHeight: number?,
	titleTextSize: number?,
	detailHeight: number?,
	detailTextSize: number?,
}

type TileParts = {
	block: Block,
	card: Frame,
	icon: GuiObject,
	title: TextLabel,
	detail: TextLabel,
}

-- Linhas de mesma altura, abaixo das do VIP e do Starter Pack
local ROW_COUNT = 3
local GAP_COUNT = ROW_COUNT + 1

local ShopContent = {}

-- Altura de todos os blocos com os vãos e a folga; abaixo disso a aba rola
function ShopContent.getHeight(): number
	return ShopConfig.VipTileHeight
		+ ShopConfig.StarterPackTileHeight
		+ ShopConfig.MinTileHeight * ROW_COUNT
		+ ShopConfig.ContentGap * GAP_COUNT
		+ ShopConfig.ContentPadding * 2
end

local function createText(text: string, font: Font, textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.FontFace = font
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = ShopConfig.TextStrokeTransparency

	return label
end

local function createBlock(parent: Instance, height: number?): Block
	local body = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(1, 1)

	local scale = Instance.new("UIScale")
	scale.Parent = body

	-- A entrada usa a altura mínima: a diferença nas telas altas não aparece
	return { body = body, height = height or ShopConfig.MinTileHeight, scale = scale }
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

-- Calmo, com o contorno verde de "já ativo"
local function createOwned(parent: Instance): Frame
	local owned = createStatus("Owned", texts.Owned, ui.CardColor, parent)
	local border = owned:FindFirstChildOfClass("UIStroke") :: UIStroke
	border.Color = LoadoutConfig.Screen.EquippedMarkColor

	return owned
end

-- A faixa do brilho é um gradiente de transparência, deslocado pelo ShopAnimations
local function createShine(parent: Instance): Shine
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

-- Das bordas para o meio, nos destaques
local function addGradient(card: Frame, edgeColor: Color3, centerColor: Color3)
	card.BackgroundColor3 = ShopConfig.FeaturedBaseColor

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, edgeColor),
		ColorSequenceKeypoint.new(0.5, centerColor),
		ColorSequenceKeypoint.new(1, edgeColor),
	})
	gradient.Parent = card
end

-- No body, para acompanhar a animação do card, e acima do hitbox
local function createBadge(text: string, parent: Instance): Badge
	local frame = SettingsElements.createCard(ShopConfig.BadgeColor, parent)
	frame.Name = "Badge"
	frame.AnchorPoint = Vector2.new(1, 0)
	frame.Position = UDim2.new(1, -ShopConfig.BadgeInset, 0, ShopConfig.BadgeInset)
	frame.Size = UDim2.fromOffset(0, ShopConfig.BadgeHeight)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.ZIndex = 7

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, ShopConfig.BadgePadding)
	padding.PaddingRight = UDim.new(0, ShopConfig.BadgePadding)
	padding.Parent = frame

	local label = createText(text, menu.TitleFont, ShopConfig.BadgeTextSize, frame)
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X

	local scale = Instance.new("UIScale")
	scale.Parent = frame

	return { frame = frame, label = label, scale = scale }
end

-- O título e, abaixo, a explicação, juntos no meio da altura, à direita do ícone
local function createTileTexts(tile: Tile, area: Instance): (TextLabel, TextLabel)
	local left = ShopConfig.TileInset + (tile.iconWidth or ShopConfig.TileIconWidth)
	local titleHeight = tile.titleHeight or ShopConfig.TileTitleHeight
	local detailHeight = tile.detailHeight or ShopConfig.TileDetailHeight
	local height = titleHeight + detailHeight
	local column = SettingsElements.createFrame(ui.BodyColor, 1, area)
	column.AnchorPoint = Vector2.new(0, 0.5)
	column.Position = UDim2.new(0, left, 0.5, 0)
	column.Size = UDim2.new(1, -left, 0, height)

	local titleTextSize = tile.titleTextSize or ShopConfig.TileTitleTextSize
	local title = createText(tile.title, menu.TitleFont, titleTextSize, column)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Size = UDim2.new(1, 0, 0, titleHeight)

	local detailTextSize = tile.detailTextSize or ShopConfig.TileDetailTextSize
	local detail = createText(tile.detail, menu.Font, detailTextSize, column)
	detail.TextXAlignment = Enum.TextXAlignment.Left
	detail.TextColor3 = ui.MutedTextColor
	detail.TextWrapped = true
	detail.Position = UDim2.fromOffset(0, titleHeight)
	detail.Size = UDim2.new(1, 0, 0, detailHeight)

	return title, detail
end

-- Card com o ícone e os textos em cima; o lugar da compra, embaixo, é de quem chama
local function createTile(tile: Tile, parent: Instance): TileParts
	local block = createBlock(parent, tile.height)
	local card = SettingsElements.createCard(tile.color, block.body)
	card.Name = tile.name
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

	local icon = tile.createIcon(area)
	local iconScale = Instance.new("UIScale")
	iconScale.Scale = tile.iconScale
	iconScale.Parent = icon

	icon.Position = UDim2.new(0, (tile.iconWidth or ShopConfig.TileIconWidth) / 2, 0.5, 0)

	local title, detail = createTileTexts(tile, area)
	block.hitbox = createHitbox(block.body)

	return { block = block, card = card, icon = icon, title = title, detail = detail }
end

-- Botão ou aviso, na largura toda, na base do card
local function placeButton(button: GuiObject)
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -ShopConfig.TileInset)
	button.Size = UDim2.new(1, -ShopConfig.TileInset * 2, 0, ShopConfig.ButtonHeight)
end

-- O preço sobre amarelo, para os dois destaques
local function highlightButton(button: TextButton)
	button.BackgroundColor3 = ui.HighlightButtonColor
	button.TextColor3 = ui.DarkTextColor
end

local function createOffer(productKey: string, parts: TileParts): Offer
	local comingSoon = createComingSoon(parts.card)
	-- No body, e não no card, para ficar por cima do hitbox
	local buyButton = createBuyButton(parts.block.body)
	placeButton(comingSoon)
	placeButton(buyButton)

	return { productKey = productKey, buyButton = buyButton, comingSoon = comingSoon }
end

local function createBoost(parent: Instance): (TileParts, Offer)
	local parts = createTile({
		name = "XpBoost",
		title = texts.BoostTitle,
		detail = texts.BoostDescription,
		color = ShopConfig.BoostColor,
		createIcon = ShopIcons.createPerson,
		iconScale = ShopConfig.PeopleIconScale,
	}, parent)

	local offer = createOffer(ShopConfig.BoostProductKey, parts)
	highlightButton(offer.buyButton)

	return parts, offer
end

local function createRation(parent: Instance): (TileParts, Offer, Shine)
	local parts = createTile({
		name = "Ration",
		title = texts.RationTitle,
		detail = texts.RationDescription,
		color = ShopConfig.FeaturedBaseColor,
		createIcon = ShopIcons.createTeam,
		iconScale = ShopConfig.PeopleIconScale,
	}, parent)
	addGradient(parts.card, ShopConfig.FeaturedEdgeColor, ShopConfig.FeaturedCenterColor)
	local shine = createShine(parts.card)

	local offer = createOffer(ShopConfig.RationProductKey, parts)
	highlightButton(offer.buyButton)

	return parts, offer, shine
end

-- O botão, o "Coming soon" e o "Owned" de um Game Pass, no mesmo lugar
local function createPassButtons(parts: TileParts): PassButtons
	local comingSoon = createComingSoon(parts.card)
	local owned = createOwned(parts.card)
	-- No body, e não no card, para ficar por cima do hitbox
	local buyButton = createBuyButton(parts.block.body)
	for _, button in { comingSoon, owned, buyButton } :: { GuiObject } do
		placeButton(button)
	end

	return { buyButton = buyButton, comingSoon = comingSoon, owned = owned }
end

local function createStarterPack(parent: Instance): (TileParts, PassButtons)
	local parts = createTile({
		name = "StarterPack",
		title = texts.StarterPackName,
		detail = texts.StarterPackDetail,
		color = ShopConfig.StarterPackColor,
		createIcon = ShopIcons.createSmg,
		iconScale = ShopConfig.SmgIconScale,
		height = ShopConfig.StarterPackTileHeight,
		iconWidth = ShopConfig.StarterPackIconWidth,
		titleHeight = ShopConfig.StarterPackTitleHeight,
		titleTextSize = ShopConfig.StarterPackTitleTextSize,
		detailHeight = ShopConfig.StarterPackDetailHeight,
		detailTextSize = ShopConfig.StarterPackDetailTextSize,
	}, parent)
	parts.detail.TextColor3 = menu.TextColor

	local buttons = createPassButtons(parts)
	highlightButton(buttons.buyButton)

	return parts, buttons
end

-- O destaque maior: degradê dourado, brilho e contorno grosso que pulsa
local function createVip(parent: Instance): (TileParts, PassButtons, Shine, UIStroke)
	local parts = createTile({
		name = "Vip",
		title = texts.VipName,
		detail = texts.VipDetail,
		color = ShopConfig.FeaturedBaseColor,
		createIcon = ShopIcons.createCrown,
		iconScale = 1,
		height = ShopConfig.VipTileHeight,
		iconWidth = ShopConfig.VipIconWidth,
		titleHeight = ShopConfig.VipTitleHeight,
		titleTextSize = ShopConfig.VipTitleTextSize,
		detailHeight = ShopConfig.VipDetailHeight,
		detailTextSize = ShopConfig.VipDetailTextSize,
	}, parent)
	addGradient(parts.card, ShopConfig.VipEdgeColor, ShopConfig.VipCenterColor)
	local shine = createShine(parts.card)
	parts.detail.RichText = true
	parts.detail.TextColor3 = menu.TextColor
	parts.detail.LineHeight = ShopConfig.VipDetailLineHeight

	local border = parts.card:FindFirstChildOfClass("UIStroke") :: UIStroke
	border.Color = VipConfig.GoldColor
	border.Thickness = ShopConfig.VipBorderThickness
	parts.title.TextColor3 = VipConfig.GoldColor

	local buttons = createPassButtons(parts)
	highlightButton(buttons.buyButton)

	return parts, buttons, shine, border
end

-- Os textos vêm do DirtCapacityOffer
local function createDirtCapacity(parent: Instance): (TileParts, DirtCapacity)
	local parts = createTile({
		name = "DirtCapacity",
		title = "",
		detail = "",
		color = ui.CardColor,
		createIcon = ShopIcons.createDirtCubes,
		iconScale = ShopConfig.DirtIconScale,
		titleTextSize = ShopConfig.DirtTitleTextSize,
	}, parent)
	local buttons = createPassButtons(parts)

	return parts, { title = parts.title, detail = parts.detail, buttons = buttons }
end

local function createDoubleDirt(parent: Instance): (TileParts, PassButtons)
	local parts = createTile({
		name = "DoubleDirt",
		title = texts.DoubleDirtTitle,
		detail = texts.DoubleDirtDescription,
		color = ui.CardColor,
		createIcon = ShopIcons.createShovel,
		iconScale = ShopConfig.DoubleDirtIconScale,
	}, parent)

	return parts, createPassButtons(parts)
end

-- Divide com as outras o que sobra das linhas de altura própria e dos vãos
local function createRowFrame(order: number, parent: Instance): Frame
	local reserved = ShopConfig.VipTileHeight
		+ ShopConfig.StarterPackTileHeight
		+ ShopConfig.ContentGap * GAP_COUNT
	local row = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 1 / ROW_COUNT, -reserved / ROW_COUNT)

	return row
end

-- As do VIP e do Starter Pack, de altura própria
local function createTallRow(order: number, height: number, parent: Instance): Frame
	local row = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, height)

	return row
end

-- Uma linha com duas colunas. Devolve as duas células
local function createRow(order: number, parent: Instance): (Frame, Frame)
	local gap = ShopConfig.ContentGap
	local row = createRowFrame(order, parent)

	local function createCell(column: number): Frame
		local cell = SettingsElements.createFrame(ui.BodyColor, 1, row)
		cell.Position = UDim2.new(column / 2, column * gap / 2, 0, 0)
		cell.Size = UDim2.new(0.5, -gap / 2, 1, 0)

		return cell
	end

	return createCell(0), createCell(1)
end

-- No body, para acompanhar a animação do card, e acima do hitbox
local function createSaving(comparedKey: string, parent: Instance): Saving
	local badge = SettingsElements.createCard(ui.HighlightButtonColor, parent)
	badge.Name = "Saving"
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -ShopConfig.SavingBadgeInset, 0, 0)
	badge.Size = UDim2.fromOffset(0, ShopConfig.SavingBadgeHeight)
	badge.AutomaticSize = Enum.AutomaticSize.X
	badge.Visible = false
	badge.ZIndex = 7

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, ShopConfig.SavingBadgePadding)
	padding.PaddingRight = UDim.new(0, ShopConfig.SavingBadgePadding)
	padding.Parent = badge

	local label = SettingsElements.createLabel("", ShopConfig.SavingBadgeTextSize, badge)
	label.FontFace = menu.TitleFont
	label.TextColor3 = ui.DarkTextColor
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X

	return { badge = badge, label = label, comparedKey = comparedKey }
end

local function createRevive(
	settings: {
		ProductKey: string,
		Name: string,
		Detail: string,
		ComparedTo: string?,
	},
	parent: Instance
): (TileParts, Offer)
	local parts = createTile({
		name = settings.ProductKey,
		title = settings.Name,
		detail = settings.Detail,
		color = ui.CardColor,
		createIcon = ShopIcons.createSyringe,
		iconScale = ShopConfig.SyringeIconScale,
	}, parent)

	local offer = createOffer(settings.ProductKey, parts)
	if settings.ComparedTo then
		offer.saving = createSaving(settings.ComparedTo, parts.block.body)
	end

	return parts, offer
end

-- O parent organiza as linhas pela LayoutOrder
function ShopContent.create(parent: Instance): Content
	local vipRow = createTallRow(1, ShopConfig.VipTileHeight, parent)
	local vip, vipButtons, vipShine, vipBorder = createVip(vipRow)
	local packRow = createTallRow(2, ShopConfig.StarterPackTileHeight, parent)
	local pack, starterPack = createStarterPack(packRow)
	local doubleCell, dirtCell = createRow(3, parent)
	local double, doubleDirt = createDoubleDirt(doubleCell)
	local dirt, dirtCapacity = createDirtCapacity(dirtCell)
	local boostCell, rationCell = createRow(4, parent)
	local boost, boostOffer = createBoost(boostCell)
	local ration, rationOffer, rationShine = createRation(rationCell)

	local blocks = { vip.block, pack.block, double.block, dirt.block, boost.block, ration.block }
	local icons = { vip.icon, pack.icon, double.icon, dirt.icon, boost.icon, ration.icon }
	local offers = { boostOffer, rationOffer }
	local reviveCells = { createRow(5, parent) }
	for index, settings in ShopConfig.SelfReviveOffers do
		local revive, offer = createRevive(settings, reviveCells[index])
		table.insert(blocks, revive.block)
		table.insert(icons, revive.icon)
		table.insert(offers, offer)
	end

	local starterPackBadge = createBadge("", pack.block.body)
	starterPackBadge.frame.Visible = false

	return {
		vipBadge = createBadge(texts.VipBadge, vip.block.body),
		starterPackBadge = starterPackBadge,
		blocks = blocks,
		icons = icons,
		offers = offers,
		vip = vipButtons,
		starterPack = starterPack,
		dirtCapacity = dirtCapacity,
		doubleDirt = doubleDirt,
		shines = { vipShine, rationShine },
		vipBorder = vipBorder,
	}
end

return table.freeze(ShopContent)
