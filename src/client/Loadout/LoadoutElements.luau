--!strict
-- Peças visuais próprias da tela de loadout, sobre as do menu de Settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)

local menu = SettingsConfig.Menu

local COIN_SIZE = 12
local COIN_HOLE_SIZE = 4
local COIN_GAP = 6

local LoadoutElements = {}

-- Botão sem texto, no estilo dos cartões do menu
function LoadoutElements.createCardButton(name: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.BackgroundColor3 = menu.CardColor
	button.BackgroundTransparency = menu.CardTransparency
	button.BorderSizePixel = 0
	button.Text = ""
	button.Parent = parent
	SettingsElements.addCorner(button)

	return button
end

local function createDiamond(size: number, color: Color3, parent: Instance)
	local diamond = SettingsElements.createFrame(color, 0, parent)
	diamond.AnchorPoint = Vector2.one / 2
	diamond.Position = UDim2.new(0, COIN_SIZE / 2 + COIN_GAP, 0.5, 0)
	diamond.Size = UDim2.fromOffset(size, size)
	diamond.Rotation = 45
end

-- Ícone de moeda seguido de um número
function LoadoutElements.createCoinAmount(amount: number, textSize: number, parent: Instance): Frame
	local holder = SettingsElements.createCard(menu.HeaderColor, parent)

	createDiamond(COIN_SIZE, menu.AccentColor, holder)
	createDiamond(COIN_HOLE_SIZE, menu.HeaderColor, holder)

	local label = SettingsElements.createLabel(tostring(amount), textSize, holder)
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.AccentColor
	label.Position = UDim2.fromOffset(COIN_SIZE + COIN_GAP * 2, 0)
	label.Size = UDim2.new(1, -(COIN_SIZE + COIN_GAP * 2), 1, 0)

	return holder
end

return table.freeze(LoadoutElements)
