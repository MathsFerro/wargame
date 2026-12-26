--!strict
-- Barra do topo do menu: a aba "SETTINGS" e os botões de resetar e de fechar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)

local menu = SettingsConfig.Menu

local TITLE = "SETTINGS"
local TAB_SIZE = Vector2.new(140, 44)
-- Afasta o Reset do fechar, para o dedo não acertar o errado
local BUTTON_GAP = 20
local CLOSE_TEXT_COLOR = Color3.fromRGB(20, 14, 8)

local SettingsHeader = {}

-- Como a aba selecionada da referência
local function createTab(parent: Instance)
	local tab = SettingsElements.createFrame(menu.SelectedCardColor, menu.CardTransparency, parent)
	tab.AnchorPoint = Vector2.new(0, 0.5)
	tab.Position = UDim2.new(0, menu.Padding, 0.5, 0)
	tab.Size = UDim2.fromOffset(TAB_SIZE.X, TAB_SIZE.Y)
	SettingsElements.addCorner(tab)
	SettingsElements.addBorder(menu.SelectedBorderColor, tab)

	local title = SettingsElements.createLabel(TITLE, menu.TitleTextSize, tab)
	title.FontFace = menu.TitleFont
	title.Size = UDim2.fromScale(1, 1)
	title.TextXAlignment = Enum.TextXAlignment.Center
end

local function createCloseButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Close"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -menu.Padding / 2, 0.5, 0)
	button.Size = UDim2.fromOffset(menu.ButtonSize, menu.ButtonSize)
	button.BackgroundColor3 = menu.CloseColor
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = "X"
	button.TextColor3 = CLOSE_TEXT_COLOR
	button.TextSize = menu.TitleTextSize
	button.Selectable = false
	-- Solta o cursor preso pela 1ª pessoa enquanto o menu está visível
	button.Modal = true
	button.Parent = parent
	SettingsElements.addCorner(button)

	return button
end

local function createResetButton(parent: Instance): TextButton
	local text = SettingsConfig.Texts.Reset
	local button = SettingsElements.createButton(`{text.Icon} {string.upper(text.Label)}`, parent)
	button.Name = "Reset"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -menu.Padding / 2 - menu.ButtonSize - BUTTON_GAP, 0.5, 0)
	button.Size = UDim2.fromOffset(menu.ResetButtonWidth, menu.ButtonSize)

	return button
end

-- Devolve o header, o botão de fechar e o de resetar. A altura é de quem posiciona a janela
function SettingsHeader.create(parent: Instance): (Frame, TextButton, TextButton)
	local header = SettingsElements.createFrame(menu.HeaderColor, menu.HeaderTransparency, parent)
	header.Name = "Header"
	createTab(header)

	return header, createCloseButton(header), createResetButton(header)
end

return table.freeze(SettingsHeader)
