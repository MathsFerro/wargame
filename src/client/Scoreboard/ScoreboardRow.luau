--!strict
-- Uma linha de uma coluna do quadro: o nome à esquerda e os números à direita. Também serve de
-- faixa do time, com o nome dele e os títulos no lugar dos valores.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local CrownIcon = require(script.Parent.Parent.Vip.CrownIcon)
local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local ScoreboardRoster = require(script.Parent.ScoreboardRoster)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ScoreboardConfig

type State = {
	_frame: Frame,
	_bar: Frame,
	_nameLabel: TextLabel,
	_crown: Frame?, -- só existe depois de a linha mostrar um VIP
	_statLabels: { [ScoreboardConfig.StatKey]: TextLabel },
}

local ScoreboardRow = {}
ScoreboardRow.__index = ScoreboardRow

export type ScoreboardRow = typeof(setmetatable({} :: State, ScoreboardRow))

local function getStatsWidth(): number
	local width = config.StatsInset
	for _, column in config.StatColumns do
		width += column.Width
	end

	return width
end

local STATS_WIDTH = getStatsWidth()

local function createStatLabels(
	frame: Frame,
	textSize: number
): { [ScoreboardConfig.StatKey]: TextLabel }
	local labels = {}
	local rightOffset = config.StatsInset

	for index = #config.StatColumns, 1, -1 do
		local column = config.StatColumns[index]
		local label = SettingsElements.createLabel("", textSize, frame)
		label.AnchorPoint = Vector2.new(1, 0)
		label.Position = UDim2.new(1, -rightOffset, 0, 0)
		label.Size = UDim2.new(0, column.Width, 1, 0)
		label.TextXAlignment = Enum.TextXAlignment.Right
		labels[column.Key] = label
		rightOffset += column.Width
	end

	return labels
end

-- O nome começa depois do recuo e acaba onde começam os números, para as reticências não os
-- invadirem
local function placeNameLabel(label: TextLabel, inset: number)
	label.Position = UDim2.fromOffset(inset, 0)
	label.Size = UDim2.new(1, -(STATS_WIDTH + inset), 1, 0)
end

local function createNameLabel(frame: Frame, textSize: number): TextLabel
	local label = SettingsElements.createLabel("", textSize, frame)
	placeNameLabel(label, config.NameInset)
	label.TextTruncate = Enum.TextTruncate.AtEnd

	return label
end

local function create(frame: Frame, textSize: number): ScoreboardRow
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, frame)
	bar.Size = UDim2.new(0, config.LocalBarWidth, 1, 0)
	bar.Visible = false

	return setmetatable({
		_frame = frame,
		_bar = bar,
		_nameLabel = createNameLabel(frame, textSize),
		_crown = nil :: Frame?,
		_statLabels = createStatLabels(frame, textSize),
	}, ScoreboardRow)
end

-- A faixa do alto da coluna, na largura toda. O nome e a cor do time chegam pelo showTitle
function ScoreboardRow.createHeading(parent: Instance): ScoreboardRow
	local frame = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	frame.Name = "Heading"
	frame.Size = UDim2.new(1, 0, 0, config.BandHeight)
	SettingsElements.addCorner(frame)

	local row = create(frame, config.HeadingTextSize)
	row._nameLabel.FontFace = menu.TitleFont
	row._nameLabel.TextSize = config.TextSize
	for _, column in config.StatColumns do
		row._statLabels[column.Key].Text = column.Title
	end

	return row
end

-- top: do alto da coluna até a linha
function ScoreboardRow.new(parent: Instance, top: number): ScoreboardRow
	local gap = config.RowGap
	local frame = SettingsElements.createFrame(ui.CardColor, 0, parent)
	frame.Position = UDim2.fromOffset(gap, top)
	frame.Size = UDim2.new(1, -gap * 2, 0, config.RowHeight - gap)
	frame.Visible = false

	return create(frame, config.TextSize)
end

function ScoreboardRow.showTitle(self: ScoreboardRow, title: string, color: Color3)
	self._nameLabel.Text = title
	self._frame.BackgroundColor3 = color
end

local function getValueText(entry: ScoreboardRoster.Entry, key: ScoreboardConfig.StatKey): string
	if key == "level" and entry.isBot then
		return BotConfig.Label
	end

	local value = entry[key]

	return if value then tostring(value) else config.MissingValueText
end

local function isBotLabel(
	entry: ScoreboardRoster.Entry,
	column: ScoreboardConfig.StatColumn
): boolean
	return column.Key == "level" and entry.isBot
end

-- A linha é reaproveitada, então o tamanho é refeito a cada vez: só o rótulo do bot pode ser mais
-- largo que a coluna do nível
local function getValueSize(
	entry: ScoreboardRoster.Entry,
	column: ScoreboardConfig.StatColumn
): number
	if not isBotLabel(entry, column) then
		return config.TextSize
	end

	return SettingsElements.getFittingTextSize(BotConfig.Label, config.TextSize, column.Width)
end

local function createCrown(frame: Frame): Frame
	local crown = CrownIcon.create(config.CrownSize, frame)
	crown.Position = UDim2.new(0, config.NameInset + config.CrownSize.X / 2, 0.5, 0)

	return crown
end

-- A linha é reaproveitada: sem VIP, a cor, a coroa e o recuo são desfeitos
local function showName(self: ScoreboardRow, entry: ScoreboardRoster.Entry)
	local crownWidth = if entry.isVip then config.CrownSize.X + config.CrownGap else 0

	if entry.isVip and not self._crown then
		self._crown = createCrown(self._frame)
	end
	if self._crown then
		self._crown.Visible = entry.isVip
	end
	self._nameLabel.Text = entry.name
	self._nameLabel.TextColor3 = if entry.isVip then VipConfig.GoldColor else menu.TextColor
	placeNameLabel(self._nameLabel, config.NameInset + crownWidth)
end

-- Sem entrada, a linha fica escondida
function ScoreboardRow.show(self: ScoreboardRow, entry: ScoreboardRoster.Entry?)
	self._frame.Visible = entry ~= nil
	if not entry then
		return
	end

	self._frame.BackgroundColor3 = if entry.isLocal then ui.SelectedCardColor else ui.CardColor
	self._bar.Visible = entry.isLocal
	showName(self, entry)

	for _, column in config.StatColumns do
		local label = self._statLabels[column.Key]
		label.Text = getValueText(entry, column.Key)
		label.TextSize = getValueSize(entry, column)
		label.TextColor3 = if isBotLabel(entry, column) then ui.MutedTextColor else menu.TextColor
	end
end

return ScoreboardRow
