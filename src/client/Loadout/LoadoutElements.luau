--!strict
-- Peças visuais próprias da tela de loadout, sobre as do menu de Settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local LOCK_SIZE = Vector2.new(16, 20) -- área do cadeado inteiro, antes da escala
local LOCK_BODY_SIZE = Vector2.new(14, 11)
local LOCK_SHACKLE_SIZE = 9
local LOCK_SHACKLE_THICKNESS = 2

-- Duas setas em sentidos opostos, em degraus de 2 px
local SWAP_SIZE = Vector2.new(16, 14)
local SWAP_STEP = 2
local SWAP_HEAD_HEIGHTS = { 6, 4, 2 } -- da base da ponta para o bico
local SWAP_SHAFT_LENGTH = SWAP_SIZE.X - #SWAP_HEAD_HEIGHTS * SWAP_STEP
local SWAP_ARROW_HEIGHT = SWAP_HEAD_HEIGHTS[1]

export type TextOptions = {
	text: string?,
	textSize: number,
	position: UDim2,
	size: UDim2,
	isTitle: boolean?, -- na fonte dos títulos
	color: Color3?,
}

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

-- Texto alinhado à esquerda, cortado com reticências se não couber
function LoadoutElements.createText(options: TextOptions, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(options.text or "", options.textSize, parent)
	label.Position = options.position
	label.Size = options.size
	label.TextTruncate = Enum.TextTruncate.AtEnd
	if options.isTitle then
		label.FontFace = menu.TitleFont
	end
	if options.color then
		label.TextColor3 = options.color
	end

	return label
end

-- Cadeado desenhado por código, para não depender de imagem. Fica no meio da altura do pai, com o
-- centro a centerX da borda esquerda
function LoadoutElements.createLock(centerX: UDim, scale: number, parent: Instance)
	local holder = Instance.new("Frame")
	holder.Name = "Lock"
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.new(centerX.Scale, centerX.Offset, 0.5, 0)
	holder.Size = UDim2.fromOffset(LOCK_SIZE.X, LOCK_SIZE.Y)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = scale
	uiScale.Parent = holder

	local body = SettingsElements.createFrame(menu.TextColor, 0, holder)
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 1)
	body.Size = UDim2.fromOffset(LOCK_BODY_SIZE.X, LOCK_BODY_SIZE.Y)
	body.ZIndex = 2
	SettingsElements.addCorner(body)

	-- Só o contorno redondo aparece; a metade de baixo fica atrás do corpo
	local shackle = SettingsElements.createFrame(menu.TextColor, 1, holder)
	shackle.AnchorPoint = Vector2.one / 2
	shackle.Position = UDim2.new(0.5, 0, 1, -LOCK_BODY_SIZE.Y)
	shackle.Size = UDim2.fromOffset(LOCK_SHACKLE_SIZE, LOCK_SHACKLE_SIZE)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = shackle
	local stroke = Instance.new("UIStroke")
	stroke.Color = menu.TextColor
	stroke.Thickness = LOCK_SHACKLE_THICKNESS
	stroke.Parent = shackle
end

-- Uma seta do ícone de troca: a haste e a ponta em degraus, a top pixels do alto do ícone
local function createSwapArrow(pointsRight: boolean, top: number, color: Color3, icon: Instance)
	local shaft = SettingsElements.createFrame(color, 0, icon)
	shaft.AnchorPoint = Vector2.new(if pointsRight then 0 else 1, 0)
	shaft.Position = UDim2.new(if pointsRight then 0 else 1, 0, 0, top + SWAP_STEP)
	shaft.Size = UDim2.fromOffset(SWAP_SHAFT_LENGTH, SWAP_ARROW_HEIGHT - SWAP_STEP * 2)

	for index, height in SWAP_HEAD_HEIGHTS do
		local distance = SWAP_SHAFT_LENGTH + (index - 1) * SWAP_STEP
		local step = SettingsElements.createFrame(color, 0, icon)
		step.AnchorPoint = shaft.AnchorPoint
		step.Position = UDim2.new(
			shaft.Position.X.Scale,
			if pointsRight then distance else -distance,
			0,
			top + (SWAP_ARROW_HEIGHT - height) / 2
		)
		step.Size = UDim2.fromOffset(SWAP_STEP, height)
	end
end

-- Ícone de troca desenhado por código: uma seta para a direita sobre uma para a esquerda. Quem
-- cria o posiciona, pelo centro
function LoadoutElements.createSwapIcon(color: Color3, parent: Instance): Frame
	local icon = Instance.new("Frame")
	icon.Name = "Swap"
	icon.AnchorPoint = Vector2.one / 2
	icon.Size = UDim2.fromOffset(SWAP_SIZE.X, SWAP_SIZE.Y)
	icon.BackgroundTransparency = 1
	icon.Parent = parent

	createSwapArrow(true, 0, color, icon)
	createSwapArrow(false, SWAP_SIZE.Y - SWAP_ARROW_HEIGHT, color, icon)

	return icon
end

return table.freeze(LoadoutElements)
