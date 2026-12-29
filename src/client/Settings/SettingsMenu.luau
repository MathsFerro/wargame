--!strict
-- Janela do menu de Settings: header, categorias à esquerda e os ajustes à direita.
-- Não cobre a tela inteira, para o jogador continuar andando e pulando no toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsChoice = require(script.Parent.SettingsChoice)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local SettingsHeader = require(script.Parent.SettingsHeader)
local SettingsPages = require(script.Parent.SettingsPages)
local SettingsSidebar = require(script.Parent.SettingsSidebar)
local SettingsSlider = require(script.Parent.SettingsSlider)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

type State = {
	_screen: ScreenGui,
	_pages: SettingsPages.SettingsPages,
	_closeButton: TextButton,
	_resetButton: TextButton,
	_sliders: { SettingsSlider.SettingsSlider },
	_choices: { SettingsChoice.SettingsChoice },
	_connections: { RBXScriptConnection },
}

local SettingsMenu = {}
SettingsMenu.__index = SettingsMenu

export type SettingsMenu = typeof(setmetatable({} :: State, SettingsMenu))

-- A área onde a janela fica: no toque, sem as faixas dos botões de ação e do analógico
local function createArea(parent: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Parent = parent

	return area
end

-- É um botão para engolir o toque: arrastar sobre o menu não gira a câmera
local function createPanel(parent: Instance): TextButton
	local panel = Instance.new("TextButton")
	panel.Name = "Panel"
	panel.Size = UDim2.new(1, -menu.Margin * 2, 1, -menu.Margin * 2)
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

-- No toque a janela sobe, vai para a esquerda e encolhe, longe dos botões de ação e do analógico
local function place(area: Frame, panel: GuiObject, header: Frame, body: Frame, isTouch: boolean)
	local reservedWidth = if isTouch then menu.TouchReservedWidth else 0
	local reservedHeight = if isTouch then menu.TouchReservedHeight else 0
	area.Size = UDim2.new(1, -reservedWidth, 1, -reservedHeight)
	panel.AnchorPoint = Vector2.new(0.5, if isTouch then 0 else 0.5)
	panel.Position = if isTouch
		then UDim2.new(0.5, 0, 0, menu.Margin)
		else UDim2.fromScale(0.5, 0.5)

	local headerHeight = if isTouch then menu.TouchHeaderHeight else menu.HeaderHeight
	header.Size = UDim2.new(1, 0, 0, headerHeight)
	body.Position = UDim2.fromOffset(0, headerHeight)
	body.Size = UDim2.new(1, 0, 1, -headerHeight)
end

local function createBody(parent: Instance): Frame
	local body = SettingsElements.createFrame(ui.BodyColor, ui.BodyTransparency, parent)
	body.Name = "Body"

	return body
end

function SettingsMenu.new(playerGui: Instance): SettingsMenu
	local screen = Instance.new("ScreenGui")
	screen.Name = "SettingsMenu"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local area = createArea(screen)
	local panel = createPanel(area)
	SettingsElements.addCorner(panel)
	SettingsElements.addBorder(ui.BorderColor, panel)
	local body = createBody(panel)
	local pages = SettingsPages.new(body)
	SettingsSidebar.create(body, function(category)
		pages:show(category)
	end)

	local header, closeButton, resetButton = SettingsHeader.create(panel)

	return setmetatable({
		_screen = screen,
		_pages = pages,
		_closeButton = closeButton,
		_resetButton = resetButton,
		_sliders = {} :: { SettingsSlider.SettingsSlider },
		_choices = {} :: { SettingsChoice.SettingsChoice },
		_connections = {
			TouchInput.observe(function(isTouch)
				place(area, panel, header, body, isTouch)
			end),
		},
	}, SettingsMenu)
end

function SettingsMenu.addSlider(
	self: SettingsMenu,
	category: string,
	text: SettingsConfig.Text,
	field: SettingsConfig.Field
): SettingsSlider.SettingsSlider
	local list = self._pages:get(category)
	local slider = SettingsSlider.new(list, {
		text = text,
		field = field,
		order = #self._sliders + 1,
	})
	-- Sem isso, arrastar o controle no toque também rola a lista
	slider:onDragChanged(function(isDragging)
		list.ScrollingEnabled = not isDragging
	end)
	table.insert(self._sliders, slider)

	return slider
end

function SettingsMenu.addChoice(
	self: SettingsMenu,
	text: SettingsConfig.Text,
	options: { string }
): SettingsChoice.SettingsChoice
	local choice = SettingsChoice.new(self._pages:get("GRAPHICS"), {
		text = text,
		options = options,
		order = #self._choices + 1,
	})
	table.insert(self._choices, choice)

	return choice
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

function SettingsMenu.onResetPressed(self: SettingsMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._resetButton.Activated:Connect(function()
			callback()
		end)
	)
end

function SettingsMenu.Destroy(self: SettingsMenu)
	for _, slider in self._sliders do
		slider:Destroy()
	end
	table.clear(self._sliders)

	for _, choice in self._choices do
		choice:Destroy()
	end
	table.clear(self._choices)

	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return SettingsMenu
