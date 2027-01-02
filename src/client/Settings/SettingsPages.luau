--!strict
-- A área dos ajustes: uma lista rolável por categoria, com uma visível por vez. Os controles
-- deslizantes ocupam a largura toda, e as escolhas dividem uma faixa por categoria.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsChoiceStrip = require(script.Parent.SettingsChoiceStrip)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local menu = SettingsConfig.Menu

-- Grossa o bastante para a criança ver que a lista rola
local SCROLL_BAR_THICKNESS = 8

type State = {
	_lists: { [string]: ScrollingFrame },
	_strips: { [string]: Frame },
}

local SettingsPages = {}
SettingsPages.__index = SettingsPages

export type SettingsPages = typeof(setmetatable({} :: State, SettingsPages))

local function createList(category: string, parent: Instance): ScrollingFrame
	-- Sem a folga, a lista corta a borda dos blocos
	local border = menu.BorderThickness
	local inset = menu.BodyPadding - border
	local left = menu.SidebarWidth + menu.BodyPadding * 2 - border
	local list = Instance.new("ScrollingFrame")
	list.Name = category
	list.Position = UDim2.fromOffset(left, inset)
	list.Size = UDim2.new(1, -left - inset, 1, -inset * 2)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = SCROLL_BAR_THICKNESS
	-- A barra só toma o lugar dos blocos quando a lista rola
	list.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	list.Visible = false
	list.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, menu.BlockGap)
	layout.Parent = list

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, border)
	padding.PaddingBottom = UDim.new(0, border)
	padding.PaddingLeft = UDim.new(0, border)
	padding.PaddingRight = UDim.new(0, border)
	padding.Parent = list

	return list
end

function SettingsPages.new(parent: Instance): SettingsPages
	local lists: { [string]: ScrollingFrame } = {}
	for _, category in SettingsConfig.Categories do
		lists[category.Id] = createList(category.Id, parent)
	end

	return setmetatable({ _lists = lists, _strips = {} :: { [string]: Frame } }, SettingsPages)
end

function SettingsPages.get(self: SettingsPages, category: string): ScrollingFrame
	return self._lists[category]
end

-- A faixa das escolhas da categoria, criada no primeiro pedido, no lugar da lista dado por order
function SettingsPages.getChoiceStrip(self: SettingsPages, category: string, order: number): Frame
	local strip = self._strips[category]
	if not strip then
		strip = SettingsChoiceStrip.create(order, self._lists[category])
		self._strips[category] = strip
	end

	return strip
end

function SettingsPages.show(self: SettingsPages, category: string)
	for name, list in self._lists do
		list.Visible = name == category
	end
end

return SettingsPages
