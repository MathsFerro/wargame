--!strict
-- Uma linha de uma coluna do quadro: o nome à esquerda e os números à direita. Também serve de
-- cabeçalho, com os títulos no lugar dos valores.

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

-- O nome começa depois do recuo e acaba onde começam os números, para as reticências não os
-- invadirem
local function placeNameLabel(label: TextLabel, inset: number)
	local statsWidth = 0
	for _, column in ScoreboardConfig.StatColumns do
		statsWidth += column.Width
	end

	label.Position = UDim2.fromOffset(inset, 0)
	label.Size = UDim2.new(1, -(statsWidth + inset), 1, 0)
end

local function createNameLabel(frame: Frame, textSize: number): TextLabel
	local label = SettingsElements.createLabel("", textSize, frame)
	placeNameLabel(label, ScoreboardConfig.NameInset)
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
		_crown = nil :: Frame?,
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

local function createCrown(frame: Frame): Frame
	local crown = CrownIcon.create(ScoreboardConfig.CrownSize, frame)
	crown.Position =
		UDim2.new(0, ScoreboardConfig.NameInset + ScoreboardConfig.CrownSize.X / 2, 0.5, 0)

	return crown
end

-- A linha é reaproveitada: sem VIP, a cor, a coroa e o recuo são desfeitos
local function showName(self: ScoreboardRow, entry: ScoreboardRoster.Entry)
	local crownWidth = if entry.isVip
		then ScoreboardConfig.CrownSize.X + ScoreboardConfig.CrownGap
		else 0

	if entry.isVip and not self._crown then
		self._crown = createCrown(self._frame)
	end
	if self._crown then
		self._crown.Visible = entry.isVip
	end
	self._nameLabel.Text = entry.name
	self._nameLabel.TextColor3 = if entry.isVip then VipConfig.GoldColor else menu.TextColor
	placeNameLabel(self._nameLabel, ScoreboardConfig.NameInset + crownWidth)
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
	showName(self, entry)

	for _, column in ScoreboardConfig.StatColumns do
		local label = self._statLabels[column.Key]
		label.Text = getValueText(entry, column.Key)
		label.TextSize = getValueSize(entry, column)
	end
end

return ScoreboardRow
