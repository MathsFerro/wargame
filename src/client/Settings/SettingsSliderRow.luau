--!strict
-- O visual da linha de um controle deslizante: rótulo, valor, botões − e + e a barra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local rowLabel = SettingsElements.RowLabel

local DECREASE_TEXT = "\u{2212}"
local INCREASE_TEXT = "+"
local CONTROL_BOTTOM = 4 -- dos botões até o pé do bloco
-- Os botões ficam logo abaixo do rótulo
local CONTROL_TOP = menu.SliderHeight - menu.ButtonSize - CONTROL_BOTTOM
-- Folga entre os botões e a barra, maior que metade da bolinha
local CONTROL_GAP = 14

export type View = {
	row: Frame,
	decrease: TextButton,
	increase: TextButton,
	hitArea: TextButton,
	track: Frame,
	fill: Frame,
	knob: Frame,
	valueLabel: TextLabel,
}

local SettingsSliderRow = {}

local function createLabel(
	text: string,
	alignment: Enum.TextXAlignment,
	parent: Instance
): TextLabel
	local label = SettingsElements.createLabel(text, rowLabel.TextSize, parent)
	label.Position = UDim2.fromOffset(rowLabel.SideInset, rowLabel.Top)
	label.Size = UDim2.new(1, -rowLabel.SideInset * 2, 0, rowLabel.Height)
	label.TextXAlignment = alignment

	return label
end

-- side 0 encosta o botão à esquerda da linha; 1, à direita
local function createStepButton(
	name: string,
	text: string,
	side: number,
	parent: Instance
): TextButton
	local button = SettingsElements.createButton(text, parent)
	button.Name = name
	button.TextSize = menu.StepTextSize
	button.AnchorPoint = Vector2.new(side, 0)
	local inset = rowLabel.SideInset * (1 - 2 * side)
	button.Position = UDim2.new(side, inset, 0, CONTROL_TOP)
	button.Size = UDim2.fromOffset(menu.ButtonSize, menu.ButtonSize)

	return button
end

-- Área de toque bem mais alta que a barra, para o dedo acertar
local function createHitArea(parent: Instance): TextButton
	local left = rowLabel.SideInset + menu.ButtonSize + CONTROL_GAP
	local hitArea = Instance.new("TextButton")
	hitArea.Name = "HitArea"
	hitArea.Position = UDim2.fromOffset(left, CONTROL_TOP)
	hitArea.Size = UDim2.new(1, -left * 2, 0, menu.ButtonSize)
	hitArea.BackgroundTransparency = 1
	hitArea.Selectable = false
	hitArea.Text = ""
	hitArea.Parent = parent

	return hitArea
end

local function createTrack(parent: Instance): Frame
	local track = SettingsElements.createFrame(ui.TrackColor, 0, parent)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromScale(0, 0.5)
	track.Size = UDim2.new(1, 0, 0, menu.TrackHeight)

	return track
end

local function createKnob(parent: Instance): Frame
	local knob = SettingsElements.createFrame(menu.KnobColor, 0, parent)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(menu.KnobSize.X, menu.KnobSize.Y)
	knob.ZIndex = 2
	SettingsElements.addCorner(knob)
	SettingsElements.addBorder(ui.BorderColor, knob)

	return knob
end

function SettingsSliderRow.create(parent: Instance, text: SettingsConfig.Text): View
	local row = SettingsElements.createCard(ui.CardColor, parent)
	row.Name = text.Label
	row.Size = UDim2.new(1, 0, 0, menu.SliderHeight)

	createLabel(`{text.Icon} {string.upper(text.Label)}`, Enum.TextXAlignment.Left, row)
	local hitArea = createHitArea(row)
	local track = createTrack(hitArea)
	local valueLabel = createLabel("", Enum.TextXAlignment.Right, row)
	valueLabel.FontFace = menu.TitleFont
	valueLabel.TextColor3 = menu.AccentColor

	return {
		row = row,
		decrease = createStepButton("Decrease", DECREASE_TEXT, 0, row),
		increase = createStepButton("Increase", INCREASE_TEXT, 1, row),
		hitArea = hitArea,
		track = track,
		fill = SettingsElements.createFrame(menu.AccentColor, 0, track),
		knob = createKnob(track),
		valueLabel = valueLabel,
	}
end

return table.freeze(SettingsSliderRow)
