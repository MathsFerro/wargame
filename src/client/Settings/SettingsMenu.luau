--!strict
-- Janela do menu de Settings: header, botão de fechar e corpo com os controles.
-- Não cobre a tela inteira, para o jogador continuar andando e pulando no toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsSlider = require(script.Parent.SettingsSlider)

local menu = SettingsConfig.Menu

local TITLE = "Settings"
local SCREEN_FRACTION = 0.9
local TITLE_SIZE = 20
local PADDING = 12
local SCROLL_BAR_THICKNESS = 4

type State = {
	_screen: ScreenGui,
	_body: ScrollingFrame,
	_closeButton: TextButton,
	_sliders: { SettingsSlider.SettingsSlider },
	_connections: { RBXScriptConnection },
}

local SettingsMenu = {}
SettingsMenu.__index = SettingsMenu

export type SettingsMenu = typeof(setmetatable({} :: State, SettingsMenu))

local function addCorner(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, menu.CornerRadius)
	corner.Parent = parent
end

-- É um botão para engolir o toque: arrastar sobre o menu não gira a câmera
local function createPanel(parent: Instance): TextButton
	local panel = Instance.new("TextButton")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromScale(SCREEN_FRACTION, SCREEN_FRACTION)
	panel.BackgroundTransparency = 1
	panel.AutoButtonColor = false
	panel.Selectable = false
	panel.Text = ""
	panel.Parent = parent

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = menu.MaxSize
	constraint.Parent = panel

	return panel
end

local function createHeader(parent: Instance): Frame
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, menu.HeaderHeight)
	header.BackgroundColor3 = menu.HeaderColor
	header.BackgroundTransparency = menu.HeaderTransparency
	header.Parent = parent
	addCorner(header)

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(PADDING, 0)
	title.Size = UDim2.new(1, -PADDING - menu.HeaderHeight, 1, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = TITLE
	title.TextColor3 = menu.TextColor
	title.TextSize = TITLE_SIZE
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = header

	return header
end

local function createCloseButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Close"
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.fromScale(1, 0)
	button.Size = UDim2.fromOffset(menu.HeaderHeight, menu.HeaderHeight)
	button.BackgroundTransparency = 1
	button.Font = Enum.Font.GothamBold
	button.Text = "X"
	button.TextColor3 = menu.TextColor
	button.TextSize = TITLE_SIZE
	button.Selectable = false
	-- Solta o cursor preso pela 1ª pessoa enquanto o menu está visível
	button.Modal = true
	button.Parent = parent

	return button
end

local function createBody(parent: Instance): ScrollingFrame
	local offset = menu.HeaderHeight + menu.Gap
	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(0, offset)
	body.Size = UDim2.new(1, 0, 1, -offset)
	body.BackgroundColor3 = menu.BodyColor
	body.BackgroundTransparency = menu.BodyTransparency
	body.BorderSizePixel = 0
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.ScrollBarThickness = SCROLL_BAR_THICKNESS
	body.Parent = parent
	addCorner(body)

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, PADDING)
	layout.Parent = body

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, PADDING)
	padding.PaddingBottom = UDim.new(0, PADDING)
	padding.PaddingLeft = UDim.new(0, PADDING)
	padding.PaddingRight = UDim.new(0, PADDING)
	padding.Parent = body

	return body
end

function SettingsMenu.new(playerGui: Instance): SettingsMenu
	local screen = Instance.new("ScreenGui")
	screen.Name = "SettingsMenu"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local panel = createPanel(screen)

	return setmetatable({
		_screen = screen,
		_body = createBody(panel),
		_closeButton = createCloseButton(createHeader(panel)),
		_sliders = {} :: { SettingsSlider.SettingsSlider },
		_connections = {} :: { RBXScriptConnection },
	}, SettingsMenu)
end

function SettingsMenu.addSlider(
	self: SettingsMenu,
	label: string,
	field: SettingsConfig.Field
): SettingsSlider.SettingsSlider
	local slider = SettingsSlider.new(self._body, {
		label = label,
		field = field,
		order = #self._sliders + 1,
	})
	-- Sem isso, arrastar o controle no toque também rola a lista
	slider:onDragChanged(function(isDragging)
		self._body.ScrollingEnabled = not isDragging
	end)
	table.insert(self._sliders, slider)

	return slider
end

function SettingsMenu.setOpen(self: SettingsMenu, isOpen: boolean)
	if not isOpen then
		-- Fechar no meio do arraste ainda salva o valor
		for _, slider in self._sliders do
			slider:stopDrag()
		end
	end
	self._screen.Enabled = isOpen
end

function SettingsMenu.onClosePressed(self: SettingsMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._closeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function SettingsMenu.Destroy(self: SettingsMenu)
	for _, slider in self._sliders do
		slider:Destroy()
	end
	table.clear(self._sliders)

	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return SettingsMenu
