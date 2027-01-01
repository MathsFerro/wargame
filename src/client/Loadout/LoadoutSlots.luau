--!strict
-- Coluna das quatro seções: primária, secundária, gadget e arremessável escolhem os itens do
-- centro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

type Section = { title: string, slot: LoadoutConfig.Slot }

-- Na ordem em que aparecem
local SECTIONS: { Section } = {
	{ title = "PRIMARY", slot = "Primary" :: LoadoutConfig.Slot },
	{ title = "SECONDARY", slot = "Secondary" :: LoadoutConfig.Slot },
	{ title = "GADGETS", slot = "Gadget" :: LoadoutConfig.Slot },
	{ title = "THROWABLES", slot = "Throwable" :: LoadoutConfig.Slot },
}
local BAR_WIDTH = 5
local ICON_SIZE = 44 -- cabe na altura da seção no celular
local TEXT_INSET = 10
local TEXT_HEIGHT = 20 -- de cada uma das duas linhas, juntas no meio da seção
local TITLE_SIZE = 11
local NAME_SIZE = 14 -- nomes longos diminuem para caber
local NAME_WIDTH = 83
local EMPTY_TEXT = "NONE"

type Entry = {
	frame: GuiObject,
	bar: Frame,
	iconHolder: Frame,
	titleLabel: TextLabel,
	nameLabel: TextLabel,
	icon: ItemIcon.ItemIcon?,
	itemId: string?,
}

type State = {
	_entries: { [string]: Entry },
	_connections: { RBXScriptConnection },
}

local LoadoutSlots = {}
LoadoutSlots.__index = LoadoutSlots

export type LoadoutSlots = typeof(setmetatable({} :: State, LoadoutSlots))

-- Título logo acima do meio e nome do item logo abaixo, à direita da miniatura
local function createText(text: string, textSize: number, isTitle: boolean, parent: Instance)
	local left = TEXT_INSET + ICON_SIZE + BAR_WIDTH
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.AnchorPoint = Vector2.new(0, if isTitle then 1 else 0)
	label.Position = UDim2.new(0, left, 0.5, 0)
	label.Size = UDim2.new(1, -left - 2, 0, TEXT_HEIGHT)
	label.TextTruncate = Enum.TextTruncate.AtEnd

	return label
end

local function createContent(title: string, frame: GuiObject): Entry
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, frame)
	bar.Size = UDim2.new(0, BAR_WIDTH, 1, 0)
	bar.Visible = false

	-- Fundo claro atrás da miniatura, para os itens escuros aparecerem
	local iconHolder = SettingsElements.createFrame(ui.PreviewColor, 0, frame)
	SettingsElements.addCorner(iconHolder)
	iconHolder.AnchorPoint = Vector2.new(0, 0.5)
	iconHolder.Position = UDim2.new(0, TEXT_INSET, 0.5, 0)
	iconHolder.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)

	local titleLabel = createText(title, TITLE_SIZE, true, frame)
	titleLabel.TextColor3 = ui.MutedTextColor

	return {
		frame = frame,
		bar = bar,
		iconHolder = iconHolder,
		titleLabel = titleLabel,
		nameLabel = createText("", NAME_SIZE, false, frame),
	}
end

local function place(frame: GuiObject, order: number)
	local count = #SECTIONS
	local gaps = config.SlotGap * (count - 1)
	frame.LayoutOrder = order
	frame.Size = UDim2.new(1, 0, 1 / count, -gaps / count)
end

local function setItem(entry: Entry, itemId: string, displayName: string)
	if entry.itemId == itemId then
		return
	end

	if entry.icon then
		entry.icon:Destroy()
	end
	entry.itemId = itemId
	entry.iconHolder.BackgroundTransparency = 0
	entry.icon = ItemIcon.new(itemId, ViewModelConfig.Items[itemId], entry.iconHolder)
	local name = string.upper(displayName)
	entry.nameLabel.Text = name
	entry.nameLabel.TextSize = SettingsElements.getFittingTextSize(name, NAME_SIZE, NAME_WIDTH)
end

local function clearItem(entry: Entry)
	if entry.icon then
		entry.icon:Destroy()
		entry.icon = nil
	end
	entry.itemId = nil
	entry.iconHolder.BackgroundTransparency = 1
	entry.nameLabel.Text = EMPTY_TEXT
end

function LoadoutSlots.new(
	parent: Instance,
	onSelected: (slot: LoadoutConfig.Slot) -> ()
): LoadoutSlots
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, config.SlotGap)
	layout.Parent = parent

	local entries: { [string]: Entry } = {}
	local connections: { RBXScriptConnection } = {}
	for order, section in SECTIONS do
		local slot = section.slot
		local button = LoadoutElements.createCardButton(slot, parent)
		place(button, order)
		SettingsElements.addBorder(ui.BorderColor, button)
		entries[slot] = createContent(section.title, button)
		table.insert(
			connections,
			button.Activated:Connect(function()
				onSelected(slot)
			end)
		)
	end

	return setmetatable({ _entries = entries, _connections = connections }, LoadoutSlots)
end

-- As seções, de cima para baixo
function LoadoutSlots.getObjects(self: LoadoutSlots): { GuiObject }
	local objects: { GuiObject } = {}
	for index, section in SECTIONS do
		objects[index] = self._entries[section.slot].frame
	end

	return objects
end

function LoadoutSlots.setEquipped(self: LoadoutSlots, loadout: LoadoutConfig.Loadout)
	for _, section in SECTIONS do
		local slot = section.slot
		local item = LoadoutCatalog.Items[(loadout :: any)[slot]]
		if item then
			setItem(self._entries[slot], item.Id, item.DisplayName)
		else
			clearItem(self._entries[slot])
		end
	end
end

function LoadoutSlots.setSelected(self: LoadoutSlots, selected: LoadoutConfig.Slot)
	for slot, entry in self._entries do
		local isSelected = slot == selected
		entry.bar.Visible = isSelected
		entry.frame.BackgroundColor3 = if isSelected then ui.SelectedCardColor else ui.CardColor
	end
end

function LoadoutSlots.Destroy(self: LoadoutSlots)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return LoadoutSlots
