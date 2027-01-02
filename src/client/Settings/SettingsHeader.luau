--!strict
-- Barra do topo do menu: o título "SETTINGS" e os botões de resetar e de fechar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local TITLE = "SETTINGS"
-- Lugar do Reset à esquerda do fechar. No toque o fechar some, e o Reset vai para o canto
local RESET_RIGHT = menu.HeaderButtonGap * 2 + ui.Tile.CloseSize

local SettingsHeader = {}

local function createTitle(parent: Instance)
	local title = SettingsElements.createLabel(TITLE, menu.TitleTextSize, parent)
	title.FontFace = menu.TitleFont
	title.Position = UDim2.fromOffset(menu.TitleInset, 0)
	title.Size = UDim2.new(1, -(menu.TitleInset + RESET_RIGHT + menu.ResetButtonWidth), 1, 0)
end

local function createCloseButton(parent: Instance): TextButton
	local button = TileElements.createCloseButton(parent)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -menu.HeaderButtonGap, 0.5, 0)
	-- Solta o cursor preso pela 1ª pessoa enquanto a janela está visível
	button.Modal = true

	return button
end

local function createResetButton(parent: Instance): TextButton
	local text = SettingsConfig.Texts.Reset
	local button = SettingsElements.createButton(`{text.Icon} {string.upper(text.Label)}`, parent)
	button.Name = "Reset"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -RESET_RIGHT, 0.5, 0)
	button.Size = UDim2.fromOffset(menu.ResetButtonWidth, menu.ButtonSize)
	button.BackgroundColor3 = ui.CardColor
	button.TextSize = menu.ResetTextSize

	return button
end

function SettingsHeader.placeReset(button: GuiObject, hasCloseButton: boolean)
	local right = if hasCloseButton then RESET_RIGHT else menu.HeaderButtonGap
	button.Position = UDim2.new(1, -right, 0.5, 0)
end

-- Devolve o header, o botão de fechar e o de resetar. A altura é de quem posiciona a janela
function SettingsHeader.create(parent: Instance): (Frame, TextButton, TextButton)
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	header.Name = "Header"
	createTitle(header)

	return header, createCloseButton(header), createResetButton(header)
end

return table.freeze(SettingsHeader)
