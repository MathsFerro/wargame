--!strict
-- A área dos ajustes: a trilha e uma lista rolável por categoria, com uma visível por vez.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)

local menu = SettingsConfig.Menu

local TRAIL_HEIGHT = 18
local TRAIL_SIZE = 16
local ROW_GAP = 8
-- Grossa o bastante para a criança ver que a lista rola
local SCROLL_BAR_THICKNESS = 8

type State = {
	_trail: TextLabel,
	_trails: { [string]: string },
	_lists: { [string]: ScrollingFrame },
}

local SettingsPages = {}
SettingsPages.__index = SettingsPages

export type SettingsPages = typeof(setmetatable({} :: State, SettingsPages))

local function createList(category: string, parent: Instance): ScrollingFrame
	local left = menu.SidebarWidth + menu.Padding * 2
	local top = menu.Padding + TRAIL_HEIGHT + ROW_GAP
	local list = Instance.new("ScrollingFrame")
	list.Name = category
	list.Position = UDim2.fromOffset(left, top)
	list.Size = UDim2.new(1, -left - menu.Padding, 1, -top - ROW_GAP)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = SCROLL_BAR_THICKNESS
	list.Visible = false
	list.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, ROW_GAP)
	layout.Parent = list

	-- Sem a folga, a lista corta a borda dos cartões
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, menu.BorderThickness)
	padding.PaddingBottom = UDim.new(0, menu.BorderThickness)
	padding.PaddingLeft = UDim.new(0, menu.BorderThickness)
	padding.PaddingRight = UDim.new(0, menu.BorderThickness)
	padding.Parent = list

	return list
end

function SettingsPages.new(parent: Instance): SettingsPages
	local left = menu.SidebarWidth + menu.Padding * 2
	local trail = SettingsElements.createLabel("", TRAIL_SIZE, parent)
	trail.Position = UDim2.fromOffset(left, menu.Padding)
	trail.Size = UDim2.new(1, -left - menu.Padding, 0, TRAIL_HEIGHT)

	local lists: { [string]: ScrollingFrame } = {}
	local trails: { [string]: string } = {}
	for _, category in SettingsConfig.Categories do
		lists[category.Id] = createList(category.Id, parent)
		trails[category.Id] = category.Trail
	end

	return setmetatable({ _trail = trail, _trails = trails, _lists = lists }, SettingsPages)
end

function SettingsPages.get(self: SettingsPages, category: string): ScrollingFrame
	return self._lists[category]
end

function SettingsPages.show(self: SettingsPages, category: string)
	self._trail.Text = self._trails[category]
	for name, list in self._lists do
		list.Visible = name == category
	end
end

return SettingsPages
