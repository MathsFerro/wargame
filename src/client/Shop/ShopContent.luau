--!strict
-- Conteúdo da loja: o destaque da Ração, a explicação dela e a seção de passes. Nada é botão: a
-- compra ainda não existe.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopIcons = require(script.Parent.ShopIcons)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local texts = ShopConfig.Texts

local SIDE_INSET = 10
local CARD_INSET = 6

local ShopContent = {}

local function createText(text: string, font: Font, textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.FontFace = font
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = ShopConfig.TextStrokeTransparency

	return label
end

-- Ocupa o lugar do botão de compra, apagado e sem ação
local function createComingSoon(parent: Instance): Frame
	local button = SettingsElements.createCard(ui.DisabledButtonColor, parent)
	button.Name = "ComingSoon"

	local label = createText(texts.ComingSoon, menu.TitleFont, ShopConfig.ButtonTextSize, button)
	label.Size = UDim2.fromScale(1, 1)

	return button
end

local function createRate(parent: Instance)
	local height = ShopConfig.FeaturedHighlightTextSize
	local rate = createText("", menu.TitleFont, ShopConfig.FeaturedRateTextSize, parent)
	rate.RichText = true
	rate.Text = `{texts.RationFrom} <font color="#{ShopConfig.FeaturedHighlightColor:ToHex()}" `
		.. `size="{ShopConfig.FeaturedHighlightTextSize}">{texts.RationTo}</font>`
	rate.AnchorPoint = Vector2.new(0, 1)
	rate.Position = UDim2.new(0, 0, 1, -SIDE_INSET)
	rate.Size = UDim2.new(1, 0, 0, height)
end

local function createFeatured(order: number, parent: Instance)
	local featured = SettingsElements.createCard(Color3.new(1, 1, 1), parent)
	featured.Name = "Ration"
	featured.LayoutOrder = order
	featured.Size = UDim2.new(1, 0, 0, ShopConfig.FeaturedHeight)

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ShopConfig.FeaturedEdgeColor),
		ColorSequenceKeypoint.new(0.5, ShopConfig.FeaturedCenterColor),
		ColorSequenceKeypoint.new(1, ShopConfig.FeaturedEdgeColor),
	})
	gradient.Parent = featured

	local iconSize = ShopConfig.FeaturedIconSize
	local icon = ShopIcons.createRation(featured)
	icon.Position = UDim2.new(0, SIDE_INSET + iconSize / 2, 0.5, 0)

	local left = SIDE_INSET + iconSize
	local right = SIDE_INSET * 2 + ShopConfig.FeaturedButtonWidth
	local middle = SettingsElements.createFrame(ui.BodyColor, 1, featured)
	middle.Position = UDim2.fromOffset(left, 0)
	middle.Size = UDim2.new(1, -left - right, 1, 0)

	local title =
		createText(texts.RationTitle, menu.TitleFont, ShopConfig.FeaturedTitleTextSize, middle)
	title.Position = UDim2.fromOffset(0, SIDE_INSET)
	title.Size = UDim2.new(1, 0, 0, ShopConfig.FeaturedTitleTextSize)
	createRate(middle)

	local button = createComingSoon(featured)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -SIDE_INSET, 0.5, 0)
	button.Size = UDim2.fromOffset(ShopConfig.FeaturedButtonWidth, ShopConfig.ButtonHeight)
end

local function createPreview(parent: Instance)
	local preview = SettingsElements.createFrame(ui.PreviewColor, 0, parent)
	preview.Position = UDim2.fromOffset(CARD_INSET, CARD_INSET)
	preview.Size = UDim2.new(1, -CARD_INSET * 2, 0, ShopConfig.CardPreviewHeight)
	SettingsElements.addCorner(preview)

	local icon = ShopIcons.createSmg(preview)
	icon.Position = UDim2.fromScale(0.5, 0.5)
end

local function createStarterPack(order: number, parent: Instance)
	local row = SettingsElements.createFrame(ui.BodyColor, 1, parent)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, ShopConfig.CardSize.Y)

	local card = SettingsElements.createCard(ui.CardColor, row)
	card.Name = "StarterPack"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.fromScale(0.5, 0)
	card.Size = UDim2.fromOffset(ShopConfig.CardSize.X, ShopConfig.CardSize.Y)
	createPreview(card)

	local nameTop = CARD_INSET + ShopConfig.CardPreviewHeight + 2
	local name = createText(texts.StarterPackName, menu.Font, ShopConfig.CardNameTextSize, card)
	name.Position = UDim2.fromOffset(0, nameTop)
	name.Size = UDim2.new(1, 0, 0, ShopConfig.CardNameTextSize + 2)

	local detail =
		createText(texts.StarterPackDetail, menu.Font, ShopConfig.CardDetailTextSize, card)
	detail.TextColor3 = ui.MutedTextColor
	detail.Position = UDim2.fromOffset(0, nameTop + ShopConfig.CardNameTextSize + 2)
	detail.Size = UDim2.new(1, 0, 0, ShopConfig.CardDetailTextSize + 3)

	local button = createComingSoon(card)
	button.AnchorPoint = Vector2.new(0, 1)
	button.Position = UDim2.new(0, CARD_INSET, 1, -CARD_INSET)
	button.Size = UDim2.new(1, -CARD_INSET * 2, 0, ShopConfig.ButtonHeight)
end

-- O parent organiza os blocos pela LayoutOrder
function ShopContent.create(parent: Instance)
	createFeatured(1, parent)

	local description =
		createText(texts.RationDescription, menu.Font, ShopConfig.DescriptionTextSize, parent)
	description.LayoutOrder = 2
	description.TextWrapped = true
	description.AutomaticSize = Enum.AutomaticSize.Y
	description.Size = UDim2.new(1, 0, 0, ShopConfig.DescriptionHeight)

	local title =
		createText(texts.PassesTitle, menu.TitleFont, ShopConfig.SectionTitleTextSize, parent)
	title.LayoutOrder = 3
	title.Size = UDim2.new(1, 0, 0, ShopConfig.SectionTitleHeight)

	createStarterPack(4, parent)
end

return table.freeze(ShopContent)
