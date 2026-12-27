--!strict
-- Centro da tela: um cartão por item do catálogo, mostrando só os do slot escolhido.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCard = require(script.Parent.LoadoutCard)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local COLUMN_COUNT = 2
local TRAIL_SIZE = 14
local SCROLL_BAR_THICKNESS = 4

type State = {
	_trail: TextLabel,
	_cards: { [string]: LoadoutCard.LoadoutCard },
}

local LoadoutItemList = {}
LoadoutItemList.__index = LoadoutItemList

export type LoadoutItemList = typeof(setmetatable({} :: State, LoadoutItemList))

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(0, config.TrailHeight)
	list.Size = UDim2.new(1, 0, 1, -config.TrailHeight)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = SCROLL_BAR_THICKNESS
	list.Parent = parent

	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.CellPadding = UDim2.fromOffset(config.Gap, config.Gap)
	layout.CellSize = UDim2.new(
		1 / COLUMN_COUNT,
		-config.Gap * (COLUMN_COUNT - 1) / COLUMN_COUNT,
		0,
		config.CardHeight
	)
	layout.Parent = list

	-- Sem a folga, a lista corta a borda dos cartões
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, menu.BorderThickness)
	padding.PaddingBottom = UDim.new(0, menu.BorderThickness)
	padding.PaddingLeft = UDim.new(0, menu.BorderThickness)
	padding.PaddingRight = UDim.new(0, SCROLL_BAR_THICKNESS + menu.BorderThickness)
	padding.Parent = list

	return list
end

function LoadoutItemList.new(parent: Instance, onViewed: (itemId: string) -> ()): LoadoutItemList
	local trail = SettingsElements.createLabel("", TRAIL_SIZE, parent)
	trail.Size = UDim2.new(1, 0, 0, config.TrailHeight)

	local list = createList(parent)
	local cards: { [string]: LoadoutCard.LoadoutCard } = {}
	for itemId, item in LoadoutCatalog.Items do
		local card = LoadoutCard.new(item, list)
		if item.IsLocked then
			card:setLocked(item.Price)
		end
		card:onPressed(function()
			onViewed(itemId)
		end)
		cards[itemId] = card
	end

	return setmetatable({ _trail = trail, _cards = cards }, LoadoutItemList)
end

function LoadoutItemList.show(
	self: LoadoutItemList,
	slot: LoadoutConfig.Slot,
	viewedId: string,
	equippedId: string
)
	self._trail.Text = string.upper(slot)

	for itemId, card in self._cards do
		card:setVisible(LoadoutCatalog.Items[itemId].Slot == slot)
		card:setViewed(itemId == viewedId)
		card:setEquipped(itemId == equippedId)
	end
end

function LoadoutItemList.Destroy(self: LoadoutItemList)
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._cards)
end

return LoadoutItemList
