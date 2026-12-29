--!strict
-- Coluna de categorias do menu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local CARD_GAP = 6
local TEXT_INSET = 12
local BAR_WIDTH = 5
local SCROLL_BAR_THICKNESS = 4

type Tab = { card: Frame, bar: Frame }

local SettingsSidebar = {}

local function createCard(category: SettingsConfig.Category, parent: Instance): Frame
	local card = SettingsElements.createCard(ui.CardColor, parent)
	card.Name = category.Id
	card.Size = UDim2.new(1, 0, 0, menu.CategoryHeight)

	local text = `{category.Icon} {category.Label}`
	local label = SettingsElements.createLabel(text, menu.CategoryTextSize, card)
	label.Position = UDim2.fromOffset(TEXT_INSET, 0)
	label.Size = UDim2.new(1, -TEXT_INSET, 1, 0)

	return card
end

local function createTab(
	category: SettingsConfig.Category,
	parent: Instance,
	onPressed: () -> ()
): Tab
	local card = createCard(category, parent)
	-- A marca da categoria selecionada
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, card)
	bar.Size = UDim2.new(0, BAR_WIDTH, 1, 0)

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

	return { card = card, bar = bar }
end

-- Rolável: em telas baixas as categorias não cabem todas, e não podem passar do fundo da janela
local function createColumn(parent: Instance): ScrollingFrame
	-- Folga para a lista não cortar a borda dos cartões
	local border = menu.BorderThickness
	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.fromOffset(menu.Padding - border, menu.Padding - border)
	sidebar.Size = UDim2.new(0, menu.SidebarWidth + border * 2, 1, -(menu.Padding - border) * 2)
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
	layout.Padding = UDim.new(0, CARD_GAP)
	layout.Parent = sidebar

	return sidebar
end

-- onSelected recebe a categoria escolhida, inclusive a inicial
function SettingsSidebar.create(parent: Instance, onSelected: (category: string) -> ())
	local sidebar = createColumn(parent)
	local tabs: { [string]: Tab } = {}

	local function selectCategory(category: string)
		for name, tab in tabs do
			local isSelected = name == category
			tab.card.BackgroundColor3 = if isSelected then ui.SelectedCardColor else ui.CardColor
			tab.bar.Visible = isSelected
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
end

return table.freeze(SettingsSidebar)
