--!strict
-- Botão da loja, na barra do topo, ao lado do de Settings: sacola desenhada por código e a tecla
-- que a abre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KeyboardInput = require(script.Parent.Parent.Input.KeyboardInput)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local TOPBAR_SLOT = 1 -- o 0 é o do Settings
local BAG_SIZE = Vector2.new(24, 18)
local BAG_BOTTOM = 10 -- da base do botão
local HANDLE_SIZE = Vector2.new(12, 14)
local HANDLE_THICKNESS = 3

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local ShopButton = {}
ShopButton.__index = ShopButton

export type ShopButton = typeof(setmetatable({} :: State, ShopButton))

local function drawBag(parent: Instance)
	-- A alça é um contorno atrás da sacola, que esconde a metade de baixo
	local handle = SettingsElements.createFrame(ui.HeaderColor, 1, parent)
	handle.AnchorPoint = Vector2.new(0.5, 1)
	handle.Position = UDim2.new(0.5, 0, 1, -BAG_BOTTOM - BAG_SIZE.Y + HANDLE_SIZE.Y / 2)
	handle.Size = UDim2.fromOffset(HANDLE_SIZE.X, HANDLE_SIZE.Y)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = handle

	local outline = Instance.new("UIStroke")
	outline.Color = menu.TextColor
	outline.Thickness = HANDLE_THICKNESS
	outline.Parent = handle

	local bag = SettingsElements.createFrame(menu.TextColor, 0, parent)
	bag.AnchorPoint = Vector2.new(0.5, 1)
	bag.Position = UDim2.new(0.5, 0, 1, -BAG_BOTTOM)
	bag.Size = UDim2.fromOffset(BAG_SIZE.X, BAG_SIZE.Y)
	bag.ZIndex = 2
	SettingsElements.addCorner(bag)
end

function ShopButton.new(playerGui: Instance): ShopButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "ShopButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.ButtonDisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	screen.Parent = playerGui

	local button = SettingsElements.createTopbarButton("Shop", TOPBAR_SLOT, screen)
	drawBag(button)
	local keyLabel = SettingsElements.createKeyLabel(ShopConfig.ToggleKey.Name, button)
	local keyboardConnection = KeyboardInput.observe(function(isKeyboard)
		keyLabel.Visible = isKeyboard
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = { keyboardConnection },
	}, ShopButton)
end

function ShopButton.onPressed(self: ShopButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function ShopButton.Destroy(self: ShopButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return ShopButton
