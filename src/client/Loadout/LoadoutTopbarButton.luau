--!strict
-- Botão da tela de loadout para quem joga por toque, na barra do topo, ao lado do de Settings. O
-- ícone é uma mochila desenhada por código.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TopbarSecondRow = require(script.Parent.Parent.Hud.TopbarSecondRow)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local config = LoadoutConfig.TopbarButton

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutTopbarButton = {}
LoadoutTopbarButton.__index = LoadoutTopbarButton

export type LoadoutTopbarButton = typeof(setmetatable({} :: State, LoadoutTopbarButton))

local function createShape(size: Vector2, bottom: number, radius: number, parent: Instance): Frame
	local shape = SettingsElements.createFrame(menu.TextColor, 0, parent)
	shape.AnchorPoint = Vector2.new(0.5, 1)
	shape.Position = UDim2.new(0.5, 0, 1, -bottom)
	shape.Size = UDim2.fromOffset(size.X, size.Y)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = shape

	return shape
end

local function drawBackpack(parent: Instance)
	-- A alça é um contorno atrás do corpo, que esconde a metade de baixo
	local handleSize = config.HandleSize
	local handleBottom = config.BodyBottom + config.BodySize.Y - handleSize.Y / 2
	local handle = createShape(handleSize, handleBottom, handleSize.X / 2, parent)
	handle.BackgroundTransparency = 1

	local outline = Instance.new("UIStroke")
	outline.Color = menu.TextColor
	outline.Thickness = config.HandleThickness
	outline.Parent = handle

	local body = createShape(config.BodySize, config.BodyBottom, config.BodyRadius, parent)
	body.ZIndex = 2

	local pocketBottom = config.BodyBottom + config.PocketBottom
	local pocket = createShape(config.PocketSize, pocketBottom, menu.CornerRadius, parent)
	pocket.BackgroundColor3 = ui.HeaderColor
	pocket.ZIndex = 3
end

-- Nasce escondido: quem decide quando aparece é o controller
function LoadoutTopbarButton.new(playerGui: Instance): LoadoutTopbarButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutTopbarButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.ButtonDisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local button = SettingsElements.createTopbarButton("Loadout", config.Slot, screen)
	drawBackpack(button)
	TopbarSecondRow.add(button, config.Slot, screen)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutTopbarButton)
end

function LoadoutTopbarButton.setVisible(self: LoadoutTopbarButton, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function LoadoutTopbarButton.onPressed(self: LoadoutTopbarButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutTopbarButton.Destroy(self: LoadoutTopbarButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return LoadoutTopbarButton
