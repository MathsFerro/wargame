--!strict
-- A votação do próximo mapa: um cartão por opção, com a contagem ao vivo, e o tempo até a partida
-- seguinte. Lê tudo dos atributos que o server publica.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MapImage = require(script.Parent.MapImage)
local MapServiceClient = require(script.Parent.MapServiceClient)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local findMap = require(script.Parent.findMap)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = MapConfig.Vote
local menu = SettingsConfig.Menu

type Card = {
	button: TextButton,
	stroke: UIStroke,
	nameLabel: TextLabel,
	countLabel: TextLabel,
	name: string,
	connections: { RBXScriptConnection },
}

type State = {
	_parent: Frame,
	_countdown: TextLabel,
	_cards: { [string]: Card },
	_selected: string?,
	_connections: { RBXScriptConnection },
}

local MapVotePanel = {}
MapVotePanel.__index = MapVotePanel

export type MapVotePanel = typeof(setmetatable({} :: State, MapVotePanel))

local function createText(textSize: number, height: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, height)
	label.BackgroundTransparency = 1
	label.FontFace = menu.Font
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.Parent = parent

	return label
end

local function readCount(mapId: string): number
	local count = workspace:GetAttribute(MapConfig.VoteCountAttributePrefix .. mapId)

	return if type(count) == "number" then count else 0
end

-- Os textos ficam acima da foto e do véu
local function createCardText(textSize: number, height: number, parent: Instance): TextLabel
	local label = createText(textSize, height, parent)
	label.TextStrokeTransparency = config.TextStrokeTransparency
	label.ZIndex = 3

	return label
end

local function createCard(map: MapConfig.Map, x: number, parent: Instance): Card
	local name = string.upper(map.Name)
	local button = SettingsElements.createButton("", parent)
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.new(0.5, x, 0, config.CardTop)
	button.Size = UDim2.fromOffset(config.CardSize.X, config.CardSize.Y)

	MapImage.create(map, config.VeilTransparency, button)

	local half = config.CardSize.Y / 2
	local nameLabel = createCardText(config.NameTextSize, half, button)
	local countLabel = createCardText(config.CountTextSize, half, button)
	countLabel.Position = UDim2.fromOffset(0, half)
	countLabel.TextColor3 = ui.MutedTextColor

	return {
		button = button,
		stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke,
		nameLabel = nameLabel,
		countLabel = countLabel,
		name = name,
		connections = {},
	}
end

local function destroyCards(self: MapVotePanel)
	for _, card in self._cards do
		for _, connection in card.connections do
			connection:Disconnect()
		end
		card.button:Destroy()
	end
	table.clear(self._cards)
end

local function refreshCards(self: MapVotePanel)
	for mapId, card in self._cards do
		local isSelected = mapId == self._selected
		card.button.BackgroundColor3 = if isSelected then ui.SelectedCardColor else ui.CardColor
		card.stroke.Color = if isSelected then menu.AccentColor else ui.BorderColor
		card.stroke.Thickness = if isSelected
			then config.SelectedThickness
			else menu.BorderThickness
		card.nameLabel.Text = if isSelected then config.SelectedMark .. card.name else card.name
		card.countLabel.Text = (
			string.gsub(config.CountText, "{count}", tostring(readCount(mapId)))
		)
	end
end

local function vote(self: MapVotePanel, mapId: string)
	if MapServiceClient.vote(mapId).Success and self._cards[mapId] then
		self._selected = mapId
		refreshCards(self)
	end
end

-- Uma votação nova. Fechada a votação, os cartões ficam como estavam, por trás do loading
local function refreshOptions(self: MapVotePanel)
	local options = workspace:GetAttribute(MapConfig.VoteOptionsAttribute)
	if type(options) ~= "string" then
		return
	end

	destroyCards(self)
	self._selected = nil

	local ids = string.split(options, ",")
	local step = config.CardSize.X + config.CardGap
	for index, mapId in ids do
		local map = findMap(mapId)
		if not map then
			continue
		end

		local card = createCard(map, (index - (#ids + 1) / 2) * step, self._parent)
		local attribute = MapConfig.VoteCountAttributePrefix .. mapId
		card.connections = {
			card.button.Activated:Connect(function()
				vote(self, mapId)
			end),
			workspace:GetAttributeChangedSignal(attribute):Connect(function()
				refreshCards(self)
			end),
		}
		self._cards[mapId] = card
	end
	refreshCards(self)
end

local function refreshCountdown(self: MapVotePanel)
	local startsAt = workspace:GetAttribute(MatchConfig.NextStartsAtAttribute)
	if type(startsAt) ~= "number" then
		return
	end

	local seconds = math.max(0, math.ceil(startsAt - workspace:GetServerTimeNow()))
	local text = string.gsub(config.CountdownText, "{seconds}", tostring(seconds))
	if self._countdown.Text ~= text then
		self._countdown.Text = text
	end
end

function MapVotePanel.new(parent: Frame): MapVotePanel
	createText(config.TitleTextSize, config.TitleHeight, parent).Text = config.Title
	local countdown = createText(config.CountdownTextSize, config.CountdownHeight, parent)
	countdown.Position = UDim2.fromOffset(0, config.CountdownTop)
	countdown.Text = ""

	local self = setmetatable(
		{
			_parent = parent,
			_countdown = countdown,
			_cards = {},
			_selected = nil,
			_connections = {},
		} :: State,
		MapVotePanel
	)

	self._connections = {
		workspace:GetAttributeChangedSignal(MapConfig.VoteOptionsAttribute):Connect(function()
			refreshOptions(self)
		end),
		RunService.Heartbeat:Connect(function()
			if workspace:GetAttribute(MatchConfig.StateAttribute) == MatchConfig.States.Result then
				refreshCountdown(self)
			end
		end),
	}
	refreshOptions(self)

	return self
end

function MapVotePanel.Destroy(self: MapVotePanel)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	destroyCards(self)
end

return MapVotePanel
