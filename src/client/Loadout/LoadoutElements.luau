--!strict
-- Peças visuais próprias da tela de loadout, sobre as do menu de Settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local LOCK_BODY_SIZE = Vector2.new(14, 11)
local LOCK_SHACKLE_SIZE = 9
local LOCK_SHACKLE_THICKNESS = 2

local LoadoutElements = {}

-- Botão sem texto, no estilo dos cartões do menu
function LoadoutElements.createCardButton(name: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.BackgroundColor3 = ui.CardColor
	button.BorderSizePixel = 0
	button.Text = ""
	button.Parent = parent
	SettingsElements.addCorner(button)

	return button
end

-- Cadeado desenhado por código, para não depender de imagem. Fica no meio da altura do pai, com o
-- centro a centerX da borda esquerda
function LoadoutElements.createLock(centerX: UDim, parent: Instance)
	local body = SettingsElements.createFrame(menu.TextColor, 0, parent)
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(centerX.Scale, centerX.Offset, 0.5, -1)
	body.Size = UDim2.fromOffset(LOCK_BODY_SIZE.X, LOCK_BODY_SIZE.Y)
	body.ZIndex = 2
	SettingsElements.addCorner(body)

	-- Só o contorno redondo aparece; a metade de baixo fica atrás do corpo
	local shackle = SettingsElements.createFrame(menu.TextColor, 1, parent)
	shackle.AnchorPoint = Vector2.one / 2
	shackle.Position = body.Position
	shackle.Size = UDim2.fromOffset(LOCK_SHACKLE_SIZE, LOCK_SHACKLE_SIZE)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = shackle
	local stroke = Instance.new("UIStroke")
	stroke.Color = menu.TextColor
	stroke.Thickness = LOCK_SHACKLE_THICKNESS
	stroke.Parent = shackle
end

return table.freeze(LoadoutElements)
