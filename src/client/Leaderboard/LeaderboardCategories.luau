--!strict
-- Grade de categorias do ranking, com os avisos da lista embaixo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LeaderboardConfig.Panel

local SECONDS_PER_MINUTE = 60

type Category = LeaderboardConfig.Category

type State = {
	_buttons: { [LeaderboardConfig.CategoryId]: TextButton },
	_notice: TextLabel,
	_connections: { RBXScriptConnection },
}

local LeaderboardCategories = {}
LeaderboardCategories.__index = LeaderboardCategories

export type LeaderboardCategories = typeof(setmetatable({} :: State, LeaderboardCategories))

-- A largura da grade, sem o vão até a lista
LeaderboardCategories.Width = config.CategoryColumns * (config.CategorySize.X + config.CategoryGap)
	- config.CategoryGap

local function createButton(category: Category, index: number, parent: Instance): TextButton
	local column = (index - 1) % config.CategoryColumns
	local row = (index - 1) // config.CategoryColumns
	local size = config.CategorySize

	local button = SettingsElements.createButton(category.Label, parent)
	button.Name = category.Id
	button.TextSize = config.CategoryTextSize
	button.Size = UDim2.fromOffset(size.X, size.Y)
	button.Position = UDim2.fromOffset(
		column * (size.X + config.CategoryGap),
		row * (size.Y + config.CategoryGap)
	)

	return button
end

local function createNotice(parent: Instance): TextLabel
	local rows = math.ceil(#LeaderboardConfig.Categories / config.CategoryColumns)
	local notice = SettingsElements.createLabel("", config.NoticeTextSize, parent)
	notice.Name = "Notice"
	notice.Position = UDim2.fromOffset(0, rows * (config.CategorySize.Y + config.CategoryGap))
	notice.Size = UDim2.fromOffset(LeaderboardCategories.Width, config.NoticeHeight)
	notice.TextColor3 = ui.MutedTextColor
	notice.TextYAlignment = Enum.TextYAlignment.Top

	return notice
end

local function getNoticeText(category: Category): string
	local minutes = LeaderboardConfig.RefreshInterval // SECONDS_PER_MINUTE
	local text = string.gsub(LeaderboardConfig.UpdateNoticeText, "{minutes}", tostring(minutes))
	if not category.IsOnlyVsPlayers then
		return text
	end

	return `{text}\n{LeaderboardConfig.VsPlayersNoticeText}`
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
		_notice = createNotice(parent),
		_connections = connections,
	}, LeaderboardCategories)
end

function LeaderboardCategories.setSelected(self: LeaderboardCategories, selected: Category)
	for id, button in self._buttons do
		local isSelected = id == selected.Id
		button.BackgroundColor3 = if isSelected then menu.AccentColor else ui.SelectedCardColor
		button.TextColor3 = if isSelected then ui.DarkTextColor else menu.TextColor
	end
	self._notice.Text = getNoticeText(selected)
end

-- Na ordem em que entram na tela
function LeaderboardCategories.getObjects(self: LeaderboardCategories): { GuiObject }
	local objects: { GuiObject } = {}
	for _, category in LeaderboardConfig.Categories do
		table.insert(objects, self._buttons[category.Id])
	end
	table.insert(objects, self._notice)

	return objects
end

function LeaderboardCategories.Destroy(self: LeaderboardCategories)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	for _, button in self._buttons do
		button:Destroy()
	end
	self._notice:Destroy()
end

return LeaderboardCategories
