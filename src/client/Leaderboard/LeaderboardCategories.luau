--!strict
-- Categorias do ranking, em uma coluna de botões.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LeaderboardConfig.Panel

type Category = LeaderboardConfig.Category

type State = {
	_buttons: { [LeaderboardConfig.CategoryId]: TextButton },
	_connections: { RBXScriptConnection },
}

local LeaderboardCategories = {}
LeaderboardCategories.__index = LeaderboardCategories

export type LeaderboardCategories = typeof(setmetatable({} :: State, LeaderboardCategories))

-- A largura da coluna, sem o vão até a lista
LeaderboardCategories.Width = config.CategorySize.X

local function createButton(category: Category, index: number, parent: Instance): TextButton
	local size = config.CategorySize
	local button = SettingsElements.createButton(category.Label, parent)
	button.Name = category.Id
	button.TextSize = config.CategoryTextSize
	button.Size = UDim2.fromOffset(size.X, size.Y)
	button.Position = UDim2.fromOffset(0, (index - 1) * (size.Y + config.CategoryGap))

	return button
end

function LeaderboardCategories.new(
	parent: Instance,
	onSelected: (category: Category) -> ()
): LeaderboardCategories
	local buttons: { [LeaderboardConfig.CategoryId]: TextButton } = {}
	local connections: { RBXScriptConnection } = {}
	for index, category in LeaderboardConfig.Categories do
		local button = createButton(category, index, parent)
		buttons[category.Id] = button
		table.insert(
			connections,
			button.Activated:Connect(function()
				onSelected(category)
			end)
		)
	end

	return setmetatable({
		_buttons = buttons,
		_connections = connections,
	}, LeaderboardCategories)
end

function LeaderboardCategories.setSelected(self: LeaderboardCategories, selected: Category)
	for id, button in self._buttons do
		local isSelected = id == selected.Id
		button.BackgroundColor3 = if isSelected then menu.AccentColor else ui.SelectedCardColor
		button.TextColor3 = if isSelected then ui.DarkTextColor else menu.TextColor
	end
end

-- Na ordem em que entram na tela
function LeaderboardCategories.getObjects(self: LeaderboardCategories): { GuiObject }
	local objects: { GuiObject } = {}
	for _, category in LeaderboardConfig.Categories do
		table.insert(objects, self._buttons[category.Id])
	end

	return objects
end

function LeaderboardCategories.Destroy(self: LeaderboardCategories)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	for _, button in self._buttons do
		button:Destroy()
	end
end

return LeaderboardCategories
