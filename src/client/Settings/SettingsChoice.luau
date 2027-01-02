--!strict
-- Bloco do menu com o nome em cima e as opções lado a lado, das quais uma fica marcada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local rowLabel = SettingsElements.RowLabel

-- Cor da opção marcada de um liga e desliga. As demais escolhas usam o amarelo de destaque, com o
-- texto escuro
local TOGGLE_COLORS: { [string]: Color3 } = {
	[SettingsConfig.Toggle.Off] = ui.LockedColor,
	[SettingsConfig.Toggle.On] = ui.DeployColor,
}

export type Options = {
	text: SettingsConfig.Text,
	options: { string },
	order: number,
}

type Option = { button: TextButton, border: UIStroke }

type State = {
	_row: Frame,
	_options: { [string]: Option },
	_value: string,
	_onSelected: (value: string) -> (),
}

local SettingsChoice = {}
SettingsChoice.__index = SettingsChoice

export type SettingsChoice = typeof(setmetatable({} :: State, SettingsChoice))

local function paintSelected(name: string, option: Option)
	local toggleColor = TOGGLE_COLORS[name]
	option.button.BackgroundColor3 = toggleColor or ui.HighlightButtonColor
	option.button.TextColor3 = if toggleColor then menu.TextColor else ui.DarkTextColor
	option.border.Color = menu.SelectedOptionBorderColor
end

local function render(self: SettingsChoice)
	for name, option in self._options do
		if name == self._value then
			paintSelected(name, option)
			continue
		end

		option.button.BackgroundColor3 = ui.SelectedCardColor
		option.button.TextColor3 = menu.TextColor
		option.border.Color = ui.BorderColor
	end
end

local function createOption(name: string, parent: Instance): Option
	local button = Instance.new("TextButton")
	button.Name = name
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = string.upper(name)
	button.TextSize = menu.OptionTextSize
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)

	return { button = button, border = SettingsElements.addBorder(ui.BorderColor, button) }
end

-- A faixa das opções, no pé do bloco, com a mesma margem nos dois lados
local function createStrip(parent: Instance): Frame
	local gap = menu.OptionGap
	local strip = Instance.new("Frame")
	strip.Name = "Options"
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.new(0, gap, 1, -gap)
	strip.Size = UDim2.new(1, -gap * 2, 0, menu.OptionHeight)
	strip.BackgroundTransparency = 1
	strip.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = strip

	return strip
end

local function createOptions(self: SettingsChoice, names: { string })
	local strip = createStrip(self._row)
	local gapShare = menu.OptionGap * (#names - 1) / #names
	for index, name in names do
		local option = createOption(name, strip)
		option.button.LayoutOrder = index
		option.button.Size = UDim2.new(1 / #names, -gapShare, 1, 0)
		-- A conexão acaba junto com o botão, no Destroy
		option.button.Activated:Connect(function()
			-- Tocar na opção já marcada não é um ajuste: não pode gravar por cima do salvo
			if name ~= self._value then
				self._onSelected(name)
			end
		end)
		self._options[name] = option
	end
end

-- parent é a faixa de escolhas da categoria, que dá a largura e a altura do bloco
function SettingsChoice.new(parent: Instance, options: Options): SettingsChoice
	local row = SettingsElements.createCard(ui.CardColor, parent)
	row.Name = options.text.Label
	row.LayoutOrder = options.order

	local text = `{options.text.Icon} {string.upper(options.text.Label)}`
	local label = SettingsElements.createLabel(text, rowLabel.TextSize, row)
	label.Position = UDim2.fromOffset(rowLabel.SideInset, rowLabel.Top)
	label.Size = UDim2.new(1, -rowLabel.SideInset * 2, 0, rowLabel.Height)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local self = setmetatable({
		_row = row,
		_options = {} :: { [string]: Option },
		_value = "",
		_onSelected = function(_value: string) end,
	}, SettingsChoice)
	createOptions(self, options.options)
	render(self)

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
