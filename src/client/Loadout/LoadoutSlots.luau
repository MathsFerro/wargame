--!strict
-- Coluna das cinco seções: primária, secundária e gadget escolhem os itens do centro; o bloco é
-- só exibido; arremessáveis ainda não existem e aparecem apagados.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

-- Com slot, a seção escolhe o item do centro; com toolName, só exibe o item; sem os dois, o item
-- ainda não existe
type Section = { title: string, slot: LoadoutConfig.Slot?, toolName: string? }

-- Na ordem em que aparecem
local SECTIONS: { Section } = {
	{ title = "PRIMARY", slot = "Primary" :: LoadoutConfig.Slot },
	{ title = "SECONDARY", slot = "Secondary" :: LoadoutConfig.Slot },
	{ title = "GADGETS", slot = "Gadget" :: LoadoutConfig.Slot },
	{ title = "THROWABLES" },
	{ title = "BLOCKS", toolName = BlockPlacementConfig.ToolName },
}
local COMING_SOON = "Coming soon"
local BAR_WIDTH = 5
local ICON_SIZE = 38 -- cabe na altura da seção no celular
local TEXT_INSET = 10
local TITLE_SIZE = 12
local NAME_SIZE = 16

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

-- Título na metade de cima e nome do item na de baixo, à direita da miniatura
local function createText(text: string, textSize: number, isTitle: boolean, parent: Instance)
	local left = TEXT_INSET + ICON_SIZE + BAR_WIDTH
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.Position = UDim2.new(0, left, if isTitle then 0.08 else 0.48, 0)
	label.Size = UDim2.new(1, -left - 2, 0.44, 0)
	label.TextTruncate = Enum.TextTruncate.AtEnd

	return label
end

local function createContent(title: string, frame: GuiObject): Entry
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, frame)
	bar.Size = UDim2.new(0, BAR_WIDTH, 1, 0)
	bar.Visible = false

	local iconHolder = Instance.new("Frame")
	iconHolder.AnchorPoint = Vector2.new(0, 0.5)
	iconHolder.Position = UDim2.new(0, TEXT_INSET, 0.5, 0)
	iconHolder.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = frame

	local titleLabel = createText(title, TITLE_SIZE, true, frame)
	titleLabel.TextColor3 = menu.MutedTextColor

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
	entry.icon = ItemIcon.new(itemId, ViewModelConfig.Items[itemId], entry.iconHolder)
	entry.nameLabel.Text = string.upper(displayName)
end

-- Seção sem ação: só exibe o item ou o "Coming soon"
local function addStaticSection(section: Section, order: number, parent: Instance)
	local card = SettingsElements.createCard(menu.CardColor, parent)
	place(card, order)
	local entry = createContent(section.title, card)

	local toolName = section.toolName
	if toolName then
		setItem(entry, toolName, InventoryConfig.DisplayNames[toolName])
		return
	end

	entry.nameLabel.Text = COMING_SOON
	entry.titleLabel.TextTransparency = menu.DisabledTextTransparency
	entry.nameLabel.TextTransparency = menu.DisabledTextTransparency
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
		if not slot then
			addStaticSection(section, order, parent)
			continue
		end

		local button = LoadoutElements.createCardButton(slot, parent)
		place(button, order)
		SettingsElements.addBorder(menu.BorderColor, button)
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

function LoadoutSlots.setEquipped(self: LoadoutSlots, loadout: LoadoutConfig.Loadout)
	for _, section in SECTIONS do
		local slot = section.slot
		if slot then
			local item = LoadoutCatalog.Items[(loadout :: any)[slot]]
			setItem(self._entries[slot], item.Id, item.DisplayName)
		end
	end
end

function LoadoutSlots.setSelected(self: LoadoutSlots, selected: LoadoutConfig.Slot)
	for slot, entry in self._entries do
		local isSelected = slot == selected
		entry.bar.Visible = isSelected
		entry.frame.BackgroundColor3 = if isSelected then menu.SelectedCardColor else menu.CardColor
	end
end

function LoadoutSlots.Destroy(self: LoadoutSlots)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return LoadoutSlots
