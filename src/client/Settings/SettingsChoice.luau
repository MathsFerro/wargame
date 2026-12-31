--!strict
-- Linha do menu com opções lado a lado, das quais uma fica marcada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local rowLabel = SettingsElements.RowLabel

local OPTIONS_TOP = 32
local OPTION_GAP = 8

export type Options = {
	text: SettingsConfig.Text,
	options: { string },
	order: number,
}

type State = {
	_row: Frame,
	_buttons: { [string]: TextButton },
	_value: string,
	_onSelected: (value: string) -> (),
}

local SettingsChoice = {}
SettingsChoice.__index = SettingsChoice

export type SettingsChoice = typeof(setmetatable({} :: State, SettingsChoice))

local function render(self: SettingsChoice)
	for option, button in self._buttons do
		local isSelected = option == self._value
		button.BackgroundColor3 = if isSelected then menu.AccentColor else ui.SelectedCardColor
		button.TextColor3 = if isSelected then ui.DarkTextColor else menu.TextColor
	end
end

local function createButton(option: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = option
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = string.upper(option)
	button.TextSize = rowLabel.TextSize
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)
	SettingsElements.addBorder(ui.BorderColor, button)

	return button
end

-- A faixa das opções, com a mesma margem nos dois lados
local function createStrip(parent: Instance): Frame
	local strip = Instance.new("Frame")
	strip.Name = "Options"
	strip.Position = UDim2.fromOffset(rowLabel.SideInset, OPTIONS_TOP)
	strip.Size = UDim2.new(1, -rowLabel.SideInset * 2, 0, menu.ButtonSize)
	strip.BackgroundTransparency = 1
	strip.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, OPTION_GAP)
	layout.Parent = strip

	return strip
end

local function createButtons(self: SettingsChoice, options: { string })
	local strip = createStrip(self._row)
	local gapShare = OPTION_GAP * (#options - 1) / #options
	for index, option in options do
		local button = createButton(option, strip)
		button.LayoutOrder = index
		button.Size = UDim2.new(1 / #options, -gapShare, 1, 0)
		-- A conexão acaba junto com o botão, no Destroy
		button.Activated:Connect(function()
			-- Tocar na opção já marcada não é um ajuste: não pode gravar por cima do salvo
			if option ~= self._value then
				self._onSelected(option)
			end
		end)
		self._buttons[option] = button
	end
end

function SettingsChoice.new(parent: Instance, options: Options): SettingsChoice
	local row = SettingsElements.createCard(ui.CardColor, parent)
	row.Name = options.text.Label
	row.LayoutOrder = options.order
	row.Size = UDim2.new(1, 0, 0, menu.RowHeight)

	local text = `{options.text.Icon} {string.upper(options.text.Label)}`
	local label = SettingsElements.createLabel(text, rowLabel.TextSize, row)
	label.Position = UDim2.fromOffset(rowLabel.SideInset, rowLabel.Top)
	label.Size = UDim2.new(1, -rowLabel.SideInset * 2, 0, rowLabel.Height)

	local self = setmetatable({
		_row = row,
		_buttons = {} :: { [string]: TextButton },
		_value = "",
		_onSelected = function(_value: string) end,
	}, SettingsChoice)
	createButtons(self, options.options)

	return self
end

function SettingsChoice.setValue(self: SettingsChoice, value: string)
	self._value = value
	render(self)
end

function SettingsChoice.setVisible(self: SettingsChoice, isVisible: boolean)
	self._row.Visible = isVisible
end

function SettingsChoice.onSelected(self: SettingsChoice, callback: (value: string) -> ())
	self._onSelected = callback
end

function SettingsChoice.Destroy(self: SettingsChoice)
	self._row:Destroy()
end

return SettingsChoice
