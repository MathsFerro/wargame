--!strict
-- Barra do topo do menu: o título "SETTINGS" e os botões de resetar e de fechar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local TITLE = "SETTINGS"
local TITLE_WIDTH = 140
-- Afasta o Reset do fechar, para o dedo não acertar o errado
local BUTTON_GAP = 20

local SettingsHeader = {}

local function createTitle(parent: Instance)
	local title = SettingsElements.createLabel(TITLE, menu.TitleTextSize, parent)
	title.FontFace = menu.TitleFont
	title.Position = UDim2.fromOffset(menu.Padding * 2, 0)
	title.Size = UDim2.new(0, TITLE_WIDTH, 1, 0)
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
	button.TextColor3 = ui.DarkTextColor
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
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	header.Name = "Header"
	createTitle(header)

	return header, createCloseButton(header), createResetButton(header)
end

return table.freeze(SettingsHeader)
