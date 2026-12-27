--!strict
-- Peças visuais do menu: blocos quase retos, borda escura e texto condensado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local menu = SettingsConfig.Menu

-- Folga entre os botões da barra do topo
local TOPBAR_GAP = 4

local SettingsElements = {}

-- Medidas do rótulo, comuns às linhas de ajuste. A altura da linha é de cada controle
SettingsElements.RowLabel = table.freeze({
	Top = 4,
	Height = 26,
	TextSize = menu.RowTextSize,
	SideInset = 10,
})

function SettingsElements.createFrame(color: Color3, transparency: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

function SettingsElements.addCorner(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, menu.CornerRadius)
	corner.Parent = parent
end

function SettingsElements.addBorder(color: Color3, parent: GuiObject): UIStroke
	local stroke = Instance.new("UIStroke")
	-- Sem isso, o contorno de um botão iria para o texto
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Thickness = menu.BorderThickness
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent

	return stroke
end

function SettingsElements.createCard(color: Color3, parent: Instance): Frame
	local card = SettingsElements.createFrame(color, menu.CardTransparency, parent)
	SettingsElements.addCorner(card)
	SettingsElements.addBorder(menu.BorderColor, card)

	return card
end

-- Botão de toque do menu, com o texto no centro
function SettingsElements.createButton(text: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = menu.SelectedCardColor
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = text
	button.TextColor3 = menu.TextColor
	button.TextSize = menu.TitleTextSize
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)
	SettingsElements.addBorder(menu.BorderColor, button)

	return button
end

-- Botão quadrado na barra do topo, sem conteúdo. slot 0 é o mais à esquerda
function SettingsElements.createTopbarButton(
	name: string,
	slot: number,
	parent: Instance
): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, TOPBAR_GAP + slot * (menu.ButtonSize + TOPBAR_GAP), 0.5, 0)
	button.Size = UDim2.fromOffset(menu.ButtonSize, menu.ButtonSize)
	button.BackgroundColor3 = menu.HeaderColor
	button.BackgroundTransparency = menu.HeaderTransparency
	button.BorderSizePixel = 0
	button.Selectable = false
	button.Text = ""
	button.Parent = parent
	SettingsElements.addCorner(button)
	SettingsElements.addBorder(menu.BorderColor, button)

	return button
end

-- Alinhado à esquerda; o texto já deve chegar em caixa alta
function SettingsElements.createLabel(text: string, textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = menu.Font
	label.Text = text
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent

	return label
end

return table.freeze(SettingsElements)
