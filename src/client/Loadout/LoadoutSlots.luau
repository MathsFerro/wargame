--!strict
-- Linha das quatro seções, acima da lista: primária, secundária, gadget e arremessável escolhem os
-- itens listados. A área de toque é mais alta que a seção desenhada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

type Section = { title: string, slot: LoadoutConfig.Slot }

-- Na ordem em que aparecem. Títulos curtos, para os quatro caberem lado a lado no celular
local SECTIONS: { Section } = {
	{ title = "PRIMARY", slot = "Primary" :: LoadoutConfig.Slot },
	{ title = "SIDEARM", slot = "Secondary" :: LoadoutConfig.Slot },
	{ title = "GADGETS", slot = "Gadget" :: LoadoutConfig.Slot },
	{ title = "THROW", slot = "Throwable" :: LoadoutConfig.Slot },
}

type Chip = { button: TextButton, frame: Frame, label: TextLabel }

type State = {
	_chips: { [string]: Chip },
	_connections: { RBXScriptConnection },
}

local LoadoutSlots = {}
LoadoutSlots.__index = LoadoutSlots

export type LoadoutSlots = typeof(setmetatable({} :: State, LoadoutSlots))

-- Larguras iguais, com o vão entre elas
local function createButton(name: string, index: number, parent: Instance): TextButton
	local count = #SECTIONS
	local gap = config.SectionGap
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = UDim2.new((index - 1) / count, (index - 1) * gap / count, 0, 0)
	button.Size = UDim2.new(1 / count, -gap * (count - 1) / count, 0, config.SectionHitHeight)
	button.BackgroundTransparency = 1
	button.Selectable = false
	button.Text = ""
	button.Parent = parent

	return button
end

local function createChip(section: Section, index: number, parent: Instance): Chip
	local button = createButton(section.slot, index, parent)
	local frame = SettingsElements.createCard(ui.SelectedCardColor, button)
	frame.Size = UDim2.new(1, 0, 0, config.SectionHeight)

	local label = SettingsElements.createLabel(section.title, config.SectionTextSize, frame)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return { button = button, frame = frame, label = label }
end

function LoadoutSlots.new(
	parent: Instance,
	onSelected: (slot: LoadoutConfig.Slot) -> ()
): LoadoutSlots
	local chips: { [string]: Chip } = {}
	local connections: { RBXScriptConnection } = {}
	for index, section in SECTIONS do
		local slot = section.slot
		local chip = createChip(section, index, parent)
		chips[slot] = chip
		table.insert(
			connections,
			chip.button.Activated:Connect(function()
				onSelected(slot)
			end)
		)
	end

	return setmetatable({ _chips = chips, _connections = connections }, LoadoutSlots)
end

-- As seções, da esquerda para a direita
function LoadoutSlots.getObjects(self: LoadoutSlots): { GuiObject }
	local objects: { GuiObject } = {}
	for index, section in SECTIONS do
		objects[index] = self._chips[section.slot].button
	end

	return objects
end

function LoadoutSlots.setSelected(self: LoadoutSlots, selected: LoadoutConfig.Slot)
	for slot, chip in self._chips do
		local isSelected = slot == selected
		chip.frame.BackgroundColor3 = if isSelected then menu.AccentColor else ui.SelectedCardColor
		chip.label.TextColor3 = if isSelected then ui.DarkTextColor else menu.TextColor
	end
end

function LoadoutSlots.Destroy(self: LoadoutSlots)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return LoadoutSlots
