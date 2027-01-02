--!strict
-- Uma linha do ranking, reaproveitada ao trocar de categoria: posição, nome e valor. A foto é só do
-- pódio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardFormat = require(script.Parent.LeaderboardFormat)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LeaderboardConfig.Panel

-- Value ausente: os dados do jogador não estão carregados
export type Content = {
	Rank: number?,
	Name: string,
	Value: number?,
	IsLocal: boolean, -- a linha do próprio jogador, destacada
}

type State = {
	frame: Frame,
	_localBar: Frame,
	_rank: TextLabel,
	_name: TextLabel,
	_value: TextLabel,
	_detail: TextLabel,
}

local LeaderboardRow = {}
LeaderboardRow.__index = LeaderboardRow

export type LeaderboardRow = typeof(setmetatable({} :: State, LeaderboardRow))

local NAME_LEFT = config.RankInset + config.RankWidth
local VALUE_RIGHT = config.ValueWidth + config.ValueInset

local function createLocalBar(frame: Frame): Frame
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, frame)
	bar.Name = "LocalBar"
	bar.Size = UDim2.new(0, config.LocalBarWidth, 1, 0)

	return bar
end

local function createName(frame: Frame): TextLabel
	local name = SettingsElements.createLabel("", config.RowTextSize, frame)
	name.Name = "PlayerName"
	name.Position = UDim2.fromOffset(NAME_LEFT, 0)
	name.Size = UDim2.new(1, -(NAME_LEFT + VALUE_RIGHT), 1, 0)
	name.TextTruncate = Enum.TextTruncate.AtEnd

	return name
end

local function createValue(frame: Frame): TextLabel
	local value = SettingsElements.createLabel("", config.RowTextSize, frame)
	value.Name = "Value"
	value.Position = UDim2.new(1, -VALUE_RIGHT, 0, 0)

	return value
end

local function createDetail(frame: Frame): TextLabel
	local width = config.ValueWidth - config.LevelWidth
	local detail = SettingsElements.createLabel("", config.XpTextSize, frame)
	detail.Name = "Detail"
	detail.Position = UDim2.new(1, -(width + config.ValueInset), 0, 0)
	detail.Size = UDim2.new(0, width, 1, 0)
	detail.TextColor3 = ui.MutedTextColor
	detail.TextXAlignment = Enum.TextXAlignment.Right

	return detail
end

function LeaderboardRow.new(parent: Instance): LeaderboardRow
	local frame = SettingsElements.createFrame(ui.BodyColor, 0, parent)
	frame.Name = "Row"

	local rank = SettingsElements.createLabel("", config.RowTextSize, frame)
	rank.Name = "Rank"
	rank.Position = UDim2.fromOffset(config.RankInset, 0)
	rank.Size = UDim2.new(0, config.RankWidth, 1, 0)

	return setmetatable({
		frame = frame,
		_localBar = createLocalBar(frame),
		_rank = rank,
		_name = createName(frame),
		_value = createValue(frame),
		_detail = createDetail(frame),
	}, LeaderboardRow)
end

-- Com detalhe, o valor fica à esquerda dele; sem, ocupa a coluna toda, alinhado à direita
local function setValue(
	self: LeaderboardRow,
	categoryId: LeaderboardConfig.CategoryId,
	value: number?
)
	local detail = if value then LeaderboardFormat.detail(categoryId, value) else nil
	self._value.Text = if value then LeaderboardFormat.value(categoryId, value) else ""
	self._value.Size = UDim2.new(0, if detail then config.LevelWidth else config.ValueWidth, 1, 0)
	self._value.TextXAlignment = if detail
		then Enum.TextXAlignment.Left
		else Enum.TextXAlignment.Right
	self._detail.Text = detail or ""
end

function LeaderboardRow.show(
	self: LeaderboardRow,
	categoryId: LeaderboardConfig.CategoryId,
	content: Content
)
	self.frame.BackgroundColor3 = if content.IsLocal then ui.SelectedCardColor else ui.BodyColor
	self._localBar.Visible = content.IsLocal
	self._rank.Text = LeaderboardFormat.rank(content.Rank)
	self._name.Text = content.Name
	setValue(self, categoryId, content.Value)
	self.frame.Visible = true
end

function LeaderboardRow.hide(self: LeaderboardRow)
	self.frame.Visible = false
end

return LeaderboardRow
