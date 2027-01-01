--!strict
-- Abas do header da tela de loadout. A área de toque é mais alta que a aba desenhada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

export type Tab = "Loadout" | "Profile" | "Shop" | "Leaderboard" | "Updates"

-- Na ordem da esquerda para a direita
local TABS: { { Id: Tab, Text: string } } = {
	{ Id = "Loadout", Text = "LOADOUT" },
	{ Id = "Shop", Text = "SHOP" },
	{ Id = "Profile", Text = "PROFILE" },
	{ Id = "Leaderboard", Text = "TOP 100" },
	{ Id = "Updates", Text = "UPDATES" },
}

type Chip = { frame: Frame, label: TextLabel, badge: Frame }

type State = {
	_chips: { [Tab]: Chip },
	_connections: { RBXScriptConnection },
}

local LoadoutTabs = {}
LoadoutTabs.__index = LoadoutTabs

export type LoadoutTabs = typeof(setmetatable({} :: State, LoadoutTabs))

local function createButton(name: string, index: number, header: Instance): TextButton
	local x = config.Padding + (index - 1) * (config.TabWidth + config.TabGap)
	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, x, 0.5, 0)
	button.Size = UDim2.fromOffset(config.TabWidth, config.TabHitHeight)
	button.BackgroundTransparency = 1
	button.Selectable = false
	button.Text = ""
	button.Parent = header

	return button
end

-- Fora da área de toque da aba, e sem capturar o toque
local function createBadge(button: Instance): Frame
	local badge = SettingsElements.createCard(ui.BadgeColor, button)
	badge.Name = "Badge"
	badge.AnchorPoint = Vector2.new(0, 0.5)
	badge.Position = UDim2.new(1, config.TabBadgeGap, 0.5, 0)
	badge.Size = UDim2.fromOffset(config.TabBadgeSize.X, config.TabBadgeSize.Y)
	badge.Visible = false

	local label = SettingsElements.createLabel(config.TabBadgeText, config.TabBadgeTextSize, badge)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return badge
end

local function createChip(text: string, button: Instance): Chip
	local frame = SettingsElements.createCard(ui.SelectedCardColor, button)
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.fromScale(0, 0.5)
	frame.Size = UDim2.new(1, 0, 0, config.TabHeight)

	local label = SettingsElements.createLabel(text, config.TabTextSize, frame)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return { frame = frame, label = label, badge = createBadge(button) }
end

function LoadoutTabs.new(header: Instance, onSelected: (tab: Tab) -> ()): LoadoutTabs
	local chips: { [Tab]: Chip } = {}
	local connections: { RBXScriptConnection } = {}
	for index, tab in TABS do
		local button = createButton(tab.Id, index, header)
		chips[tab.Id] = createChip(tab.Text, button)
		table.insert(
			connections,
			button.Activated:Connect(function()
				onSelected(tab.Id)
			end)
		)
	end

	return setmetatable({ _chips = chips, _connections = connections }, LoadoutTabs)
end

function LoadoutTabs.setSelected(self: LoadoutTabs, selected: Tab)
	for id, chip in self._chips do
		local isSelected = id == selected
		chip.frame.BackgroundColor3 = if isSelected then menu.AccentColor else ui.SelectedCardColor
		chip.label.TextColor3 = if isSelected then ui.DarkTextColor else menu.TextColor
	end
end

function LoadoutTabs.setBadgeVisible(self: LoadoutTabs, tab: Tab, isVisible: boolean)
	self._chips[tab].badge.Visible = isVisible
end

function LoadoutTabs.Destroy(self: LoadoutTabs)
	for _, connection in self._connections do
		connection:Disconnect()
	end
end

return LoadoutTabs
