--!strict
-- Janela da loja: header com o fechar e o conteúdo com rolagem. Como a do Settings, não cobre a
-- tela inteira, para o jogador continuar andando e pulando no toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

type State = {
	_screen: ScreenGui,
	_list: ScrollingFrame,
	_closeButton: TextButton,
	_connections: { RBXScriptConnection },
}

local ShopMenu = {}
ShopMenu.__index = ShopMenu

export type ShopMenu = typeof(setmetatable({} :: State, ShopMenu))

local function createHeader(parent: Instance): (Frame, TextButton)
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	header.Name = "Header"

	local title = SettingsElements.createLabel(ShopConfig.Texts.Title, menu.TitleTextSize, header)
	title.FontFace = menu.TitleFont
	title.Position = UDim2.fromOffset(menu.Padding * 2, 0)
	title.Size = UDim2.new(1, -menu.ButtonSize - menu.Padding * 3, 1, 0)

	return header, SettingsElements.createCloseButton(header)
end

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "Content"
	list.BackgroundColor3 = ui.BodyColor
	list.BackgroundTransparency = ui.BodyTransparency
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = ShopConfig.ScrollBarThickness
	list.Selectable = false
	list.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, ShopConfig.ContentGap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	-- Também evita que a rolagem corte o contorno dos blocos
	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, ShopConfig.ContentPadding)
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.Parent = list

	return list
end

local function place(
	area: Frame,
	panel: GuiObject,
	header: Frame,
	list: ScrollingFrame,
	isTouch: boolean
)
	SettingsElements.placeWindow(area, panel, isTouch)
	if not isTouch then
		area.Position = UDim2.fromOffset(0, ShopConfig.DesktopReservedHeight / 2)
		area.Size = UDim2.new(1, 0, 1, -ShopConfig.DesktopReservedHeight)
	else
		area.Position = UDim2.new()
	end

	local headerHeight = if isTouch then menu.TouchHeaderHeight else menu.HeaderHeight
	header.Size = UDim2.new(1, 0, 0, headerHeight)
	list.Position = UDim2.fromOffset(0, headerHeight)
	list.Size = UDim2.new(1, 0, 1, -headerHeight)
end

-- Nasce fechada
function ShopMenu.new(playerGui: Instance): ShopMenu
	local screen = Instance.new("ScreenGui")
	screen.Name = "ShopMenu"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = ShopConfig.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local area, panel = SettingsElements.createWindow(ShopConfig.MaxSize, screen)
	local list = createList(panel)
	ShopContent.create(list)
	local header, closeButton = createHeader(panel)

	return setmetatable({
		_screen = screen,
		_list = list,
		_closeButton = closeButton,
		_connections = {
			TouchInput.observe(function(isTouch)
				place(area, panel, header, list, isTouch)
			end),
		},
	}, ShopMenu)
end

-- Abre sempre no topo
function ShopMenu.setOpen(self: ShopMenu, isOpen: boolean)
	if isOpen then
		self._list.CanvasPosition = Vector2.zero
	end
	self._screen.Enabled = isOpen
end

function ShopMenu.onClosePressed(self: ShopMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._closeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function ShopMenu.Destroy(self: ShopMenu)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return ShopMenu
