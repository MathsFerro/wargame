--!strict
-- Coluna de categorias do menu: um bloco por categoria, com o ícone em cima do nome. A escolhida
-- fica amarela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local SCROLL_BAR_THICKNESS = 4

type Tab = { card: Frame, icon: TextLabel, label: TextLabel }

local SettingsSidebar = {}

local function createText(text: string, textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createTab(
	category: SettingsConfig.Category,
	parent: Instance,
	onPressed: () -> ()
): Tab
	local card = SettingsElements.createCard(ui.CardColor, parent)
	card.Name = category.Id

	-- O ícone ocupa o que sobra acima do nome
	local icon = createText(category.Icon, menu.CategoryIconSize, card)
	icon.Size = UDim2.new(1, 0, 1, -menu.CategoryLabelHeight)

	local label = createText(category.Label, menu.CategoryTextSize, card)
	label.FontFace = menu.TitleFont
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.fromScale(0, 1)
	label.Size = UDim2.new(1, 0, 0, menu.CategoryLabelHeight)
	label.TextYAlignment = Enum.TextYAlignment.Top

	local hitArea = Instance.new("TextButton")
	hitArea.Name = "HitArea"
	hitArea.Size = UDim2.fromScale(1, 1)
	hitArea.BackgroundTransparency = 1
	hitArea.Selectable = false
	hitArea.Text = ""
	hitArea.Parent = card
	-- A conexão acaba junto com o botão, quando a tela é destruída
	hitArea.Activated:Connect(function()
		onPressed()
	end)

	return { card = card, icon = icon, label = label }
end

-- Rolável: em telas baixas as categorias não cabem todas, e não podem passar do fundo da janela
local function createColumn(parent: Instance): ScrollingFrame
	-- Folga para a lista não cortar a borda dos blocos
	local border = menu.BorderThickness
	local inset = menu.BodyPadding - border
	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.fromOffset(inset, inset)
	sidebar.Size = UDim2.new(0, menu.SidebarWidth + border * 2, 1, -inset * 2)
	sidebar.BackgroundTransparency = 1
	sidebar.BorderSizePixel = 0
	sidebar.CanvasSize = UDim2.new()
	sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
	sidebar.ScrollBarThickness = SCROLL_BAR_THICKNESS
	sidebar.Parent = parent

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, border)
	padding.PaddingBottom = UDim.new(0, border)
	padding.PaddingLeft = UDim.new(0, border)
	padding.PaddingRight = UDim.new(0, border)
	padding.Parent = sidebar

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, menu.BlockGap)
	layout.Parent = sidebar

	return sidebar
end

local function paint(tab: Tab, isSelected: boolean)
	local textColor = if isSelected then ui.DarkTextColor else menu.TextColor
	tab.card.BackgroundColor3 = if isSelected then ui.HighlightButtonColor else ui.CardColor
	tab.icon.TextColor3 = textColor
	tab.label.TextColor3 = textColor
end

-- onSelected recebe a categoria escolhida, inclusive a inicial. Devolve a função que troca a altura
-- dos blocos: baixos na janela do toque em jogo, altos na do centro
function SettingsSidebar.create(
	parent: Instance,
	onSelected: (category: string) -> ()
): (isCompact: boolean) -> ()
	local sidebar = createColumn(parent)
	local tabs: { [string]: Tab } = {}

	local function selectCategory(category: string)
		for name, tab in tabs do
			paint(tab, name == category)
		end
		onSelected(category)
	end

	for index, category in SettingsConfig.Categories do
		local tab = createTab(category, sidebar, function()
			selectCategory(category.Id)
		end)
		tab.card.LayoutOrder = index
		tabs[category.Id] = tab
	end

	selectCategory(SettingsConfig.Categories[1].Id)

	return function(isCompact: boolean)
		local height = if isCompact then menu.TouchCategoryHeight else menu.CategoryHeight
		local iconSize = if isCompact then menu.TouchCategoryIconSize else menu.CategoryIconSize
		local labelHeight = if isCompact
			then menu.TouchCategoryLabelHeight
			else menu.CategoryLabelHeight
		for _, tab in tabs do
			tab.card.Size = UDim2.new(1, 0, 0, height)
			tab.icon.TextSize = iconSize
			tab.icon.Size = UDim2.new(1, 0, 1, -labelHeight)
			tab.label.Size = UDim2.new(1, 0, 0, labelHeight)
		end
	end
end

return table.freeze(SettingsSidebar)
