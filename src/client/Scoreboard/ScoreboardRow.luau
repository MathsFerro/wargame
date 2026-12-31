--!strict
-- Uma linha de uma coluna do quadro: o nome à esquerda e os números à direita. Também serve de
-- cabeçalho, com os títulos no lugar dos valores.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local ScoreboardRoster = require(script.Parent.ScoreboardRoster)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

type State = {
	_frame: Frame,
	_bar: Frame,
	_nameLabel: TextLabel,
	_statLabels: { [ScoreboardConfig.StatKey]: TextLabel },
}

local ScoreboardRow = {}
ScoreboardRow.__index = ScoreboardRow

export type ScoreboardRow = typeof(setmetatable({} :: State, ScoreboardRow))

local function createStatLabels(
	frame: Frame,
	textSize: number
): { [ScoreboardConfig.StatKey]: TextLabel }
	local labels = {}
	local rightOffset = 0

	for index = #ScoreboardConfig.StatColumns, 1, -1 do
		local column = ScoreboardConfig.StatColumns[index]
		local label = SettingsElements.createLabel("", textSize, frame)
		label.AnchorPoint = Vector2.new(1, 0)
		label.Position = UDim2.new(1, -rightOffset, 0, 0)
		label.Size = UDim2.new(0, column.Width, 1, 0)
		label.TextXAlignment = Enum.TextXAlignment.Center
		labels[column.Key] = label
		rightOffset += column.Width
	end

	return labels
end

local function createNameLabel(frame: Frame, textSize: number): TextLabel
	local statsWidth = 0
	for _, column in ScoreboardConfig.StatColumns do
		statsWidth += column.Width
	end

	local label = SettingsElements.createLabel("", textSize, frame)
	label.Position = UDim2.fromOffset(ScoreboardConfig.NameInset, 0)
	label.Size = UDim2.new(1, -(statsWidth + ScoreboardConfig.NameInset), 1, 0)
	label.TextTruncate = Enum.TextTruncate.AtEnd

	return label
end

local function create(parent: Instance, top: number, height: number, textSize: number)
	local frame = SettingsElements.createFrame(ui.CardColor, 1, parent)
	frame.Position = UDim2.fromOffset(0, top)
	-- 1 px de respiro entre as linhas
	frame.Size = UDim2.new(1, 0, 0, height - 1)

	local bar = SettingsElements.createFrame(menu.AccentColor, 0, frame)
	bar.Size = UDim2.new(0, ScoreboardConfig.LocalBarWidth, 1, 0)
	bar.Visible = false

	return setmetatable({
		_frame = frame,
		_bar = bar,
		_nameLabel = createNameLabel(frame, textSize),
		_statLabels = createStatLabels(frame, textSize),
	}, ScoreboardRow)
end

function ScoreboardRow.createHeading(parent: Instance, top: number): ScoreboardRow
	local height = ScoreboardConfig.HeadingHeight
	local row = create(parent, top, height, ScoreboardConfig.HeadingTextSize)
	row._nameLabel.Text = ScoreboardConfig.NameTitle
	row._nameLabel.TextColor3 = ui.MutedTextColor

	for _, column in ScoreboardConfig.StatColumns do
		local label = row._statLabels[column.Key]
		label.Text = column.Title
		label.TextColor3 = ui.MutedTextColor
	end

	return row
end

function ScoreboardRow.new(parent: Instance, top: number): ScoreboardRow
	return create(parent, top, ScoreboardConfig.RowHeight, ScoreboardConfig.TextSize)
end

local function getValueText(entry: ScoreboardRoster.Entry, key: ScoreboardConfig.StatKey): string
	if key == "level" and entry.isBot then
		return BotConfig.Label
	end

	local value = entry[key]

	return if value then tostring(value) else ScoreboardConfig.MissingValueText
end

-- A linha é reaproveitada, então o tamanho é refeito a cada vez: só o rótulo do bot é mais largo que
-- a coluna do nível
local function getValueSize(
	entry: ScoreboardRoster.Entry,
	column: ScoreboardConfig.StatColumn
): number
	if column.Key ~= "level" or not entry.isBot then
		return ScoreboardConfig.TextSize
	end

	return SettingsElements.getFittingTextSize(
		BotConfig.Label,
		ScoreboardConfig.TextSize,
		column.Width
	)
end

-- Sem entrada, a linha fica escondida
function ScoreboardRow.show(self: ScoreboardRow, entry: ScoreboardRoster.Entry?)
	self._frame.Visible = entry ~= nil
	if not entry then
		return
	end

	self._frame.BackgroundColor3 = if entry.isLocal then ui.SelectedCardColor else ui.CardColor
	self._frame.BackgroundTransparency = 0
	self._bar.Visible = entry.isLocal
	self._nameLabel.Text = entry.name

	for _, column in ScoreboardConfig.StatColumns do
		local label = self._statLabels[column.Key]
		label.Text = getValueText(entry, column.Key)
		label.TextSize = getValueSize(entry, column)
	end
end

return ScoreboardRow
