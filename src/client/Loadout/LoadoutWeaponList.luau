--!strict
-- Centro da tela: um cartão por arma do catálogo, mostrando só as do slot escolhido.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCard = require(script.Parent.LoadoutCard)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local COLUMN_COUNT = 2
local TRAIL_SIZE = 14
local SCROLL_BAR_THICKNESS = 4

type State = {
	_trail: TextLabel,
	_cards: { [string]: LoadoutCard.LoadoutCard },
}

local LoadoutWeaponList = {}
LoadoutWeaponList.__index = LoadoutWeaponList

export type LoadoutWeaponList = typeof(setmetatable({} :: State, LoadoutWeaponList))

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

function LoadoutWeaponList.new(
	parent: Instance,
	onViewed: (weaponId: string) -> ()
): LoadoutWeaponList
	local trail = SettingsElements.createLabel("", TRAIL_SIZE, parent)
	trail.Size = UDim2.new(1, 0, 0, config.TrailHeight)

	local list = createList(parent)
	local cards: { [string]: LoadoutCard.LoadoutCard } = {}
	for weaponId, weapon in WeaponConfig.Weapons do
		local card = LoadoutCard.new(weapon, list)
		card:onPressed(function()
			onViewed(weaponId)
		end)
		cards[weaponId] = card
	end

	return setmetatable({ _trail = trail, _cards = cards }, LoadoutWeaponList)
end

function LoadoutWeaponList.show(
	self: LoadoutWeaponList,
	slot: WeaponConfig.Slot,
	viewedId: string,
	equippedId: string
)
	self._trail.Text = string.upper(slot)

	for weaponId, card in self._cards do
		card:setVisible(WeaponConfig.Weapons[weaponId].Slot == slot)
		card:setViewed(weaponId == viewedId)
		card:setEquipped(weaponId == equippedId)
	end
end

function LoadoutWeaponList.Destroy(self: LoadoutWeaponList)
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._cards)
end

return LoadoutWeaponList
