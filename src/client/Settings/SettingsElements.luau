--!strict
-- Peças visuais do menu: blocos quase retos, borda escura e texto condensado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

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
	local card = SettingsElements.createFrame(color, 0, parent)
	SettingsElements.addCorner(card)
	SettingsElements.addBorder(ui.BorderColor, card)

	return card
end

-- Botão de toque do menu, com o texto no centro
function SettingsElements.createButton(text: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = ui.SelectedCardColor
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = text
	button.TextColor3 = menu.TextColor
	button.TextSize = menu.TitleTextSize
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)
	SettingsElements.addBorder(ui.BorderColor, button)

	return button
end

-- Distância da esquerda da barra do topo até o começo de um slot
function SettingsElements.getTopbarSlotX(slot: number): number
	return TOPBAR_GAP + slot * (menu.ButtonSize + TOPBAR_GAP)
end

-- Botão quadrado da barra do topo. O botão é só a área de toque; o desenho vai na face, sem
-- conteúdo, que o MenuButtons pinta e encolhe. slot 0 é o mais à esquerda
function SettingsElements.createTopbarButton(
	name: string,
	slot: number,
	parent: Instance
): (TextButton, Frame)
	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, SettingsElements.getTopbarSlotX(slot), 0.5, 0)
	button.Size = UDim2.fromOffset(menu.ButtonSize, menu.ButtonSize)
	button.BackgroundTransparency = 1
	button.Selectable = false
	button.Text = ""
	button.Parent = parent

	local face = SettingsElements.createFrame(ui.HeaderColor, 0, button)
	face.Name = "Face"
	face.AnchorPoint = Vector2.one / 2
	face.Position = UDim2.fromScale(0.5, 0.5)
	face.Size = UDim2.fromOffset(menu.ButtonSize, menu.ButtonSize)
	SettingsElements.addCorner(face)
	SettingsElements.addBorder(ui.BorderColor, face)
	Instance.new("UIScale").Parent = face

	return button, face
end

-- Fechar no canto direito do header de uma janela
function SettingsElements.createCloseButton(parent: Instance): TextButton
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
	-- Solta o cursor preso pela 1ª pessoa enquanto a janela está visível
	button.Modal = true
	button.Parent = parent
	SettingsElements.addCorner(button)

	return button
end

-- Janela sem tela cheia: a área onde ela fica e o painel, limitado a maxSize. O painel é um botão
-- para engolir o toque: arrastar sobre ele não gira a câmera
function SettingsElements.createWindow(maxSize: Vector2, parent: Instance): (Frame, TextButton)
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Parent = parent

	local panel = Instance.new("TextButton")
	panel.Name = "Panel"
	panel.Size = UDim2.new(1, -menu.Margin * 2, 1, -menu.Margin * 2)
	panel.BackgroundTransparency = 1
	panel.AutoButtonColor = false
	panel.Selectable = false
	panel.Text = ""
	panel.Parent = area

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = maxSize
	constraint.Parent = panel
	SettingsElements.addCorner(panel)
	SettingsElements.addBorder(ui.BorderColor, panel)

	return area, panel
end

-- No toque a janela sobe, vai para a esquerda e encolhe, longe dos botões de ação e do analógico
function SettingsElements.placeWindow(area: Frame, panel: GuiObject, isTouch: boolean)
	local reservedWidth = if isTouch then menu.TouchReservedWidth else 0
	local reservedHeight = if isTouch then menu.TouchReservedHeight else 0
	area.Size = UDim2.new(1, -reservedWidth, 1, -reservedHeight)
	panel.AnchorPoint = Vector2.new(0.5, if isTouch then 0 else 0.5)
	panel.Position = if isTouch
		then UDim2.new(0.5, 0, 0, menu.Margin)
		else UDim2.fromScale(0.5, 0.5)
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

-- O maior tamanho, até maxTextSize, em que o texto cabe em uma linha da largura dada
function SettingsElements.getFittingTextSize(
	text: string,
	maxTextSize: number,
	width: number
): number
	local characterCount = math.max(utf8.len(text) or #text, 1)

	return math.min(maxTextSize, math.floor(width / (characterCount * ui.FontCharacterWidth)))
end

return table.freeze(SettingsElements)
