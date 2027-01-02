--!strict
-- Botão "CHANGE" de um bloco do mosaico: o ícone de troca e, nos blocos das armas, o texto ao lado.
-- O da primária é o destaque amarelo; os demais são neutros.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen.Mosaic

export type Options = {
	isHighlighted: boolean,
	hasText: boolean,
}

local LoadoutChangeButton = {}

-- Ícone e texto lado a lado, juntos no centro do botão
local function createContent(color: Color3, hasText: boolean, button: Instance)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.Parent = button

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, config.ChangeIconGap)
	layout.Parent = content

	local icon = LoadoutElements.createSwapIcon(color, content)
	icon.LayoutOrder = 1
	if not hasText then
		return
	end

	local label = SettingsElements.createLabel(config.ChangeText, config.ChangeTextSize, content)
	label.LayoutOrder = 2
	label.FontFace = menu.TitleFont
	label.TextColor3 = color
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X
end

-- Quem cria posiciona e dá o tamanho
function LoadoutChangeButton.create(options: Options, parent: Instance): TextButton
	local button = LoadoutElements.createCardButton("Change", parent)
	button.BackgroundColor3 = if options.isHighlighted
		then ui.HighlightButtonColor
		else ui.CardColor
	button.Selectable = false
	SettingsElements.addBorder(ui.BorderColor, button)

	local color = if options.isHighlighted then ui.DarkTextColor else menu.TextColor
	createContent(color, options.hasText, button)

	return button
end

return table.freeze(LoadoutChangeButton)
