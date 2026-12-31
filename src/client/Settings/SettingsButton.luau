--!strict
-- Botão do menu (ver MenuButtons): engrenagem desenhada por código. Com mouse e
-- teclado fica escondido, e o menu abre só pela tecla.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KeyboardInput = require(script.Parent.Parent.Input.KeyboardInput)
local MenuButtons = require(script.Parent.Parent.Hud.MenuButtons)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local GEAR_SIZE = 24
local TOOTH_WIDTH = 5
local TOOTH_COUNT = 4 -- cada barra cruza o centro e forma dois dentes
local DISC_SIZE = 18
local HOLE_SIZE = 8

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local SettingsButton = {}
SettingsButton.__index = SettingsButton

export type SettingsButton = typeof(setmetatable({} :: State, SettingsButton))

local function createShape(size: Vector2, color: Color3, parent: Instance): Frame
	local shape = Instance.new("Frame")
	shape.AnchorPoint = Vector2.new(0.5, 0.5)
	shape.Position = UDim2.fromScale(0.5, 0.5)
	shape.Size = UDim2.fromOffset(size.X, size.Y)
	shape.BackgroundColor3 = color
	shape.BorderSizePixel = 0
	shape.Parent = parent

	return shape
end

local function round(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = parent
end

local function drawGear(parent: Instance)
	for index = 1, TOOTH_COUNT do
		local tooth = createShape(Vector2.new(TOOTH_WIDTH, GEAR_SIZE), menu.TextColor, parent)
		tooth.Rotation = (index - 1) * 180 / TOOTH_COUNT
	end

	round(createShape(Vector2.one * DISC_SIZE, menu.TextColor, parent))
	local hole = createShape(Vector2.one * HOLE_SIZE, ui.HeaderColor, parent)
	hole.ZIndex = 2
	round(hole)
end

function SettingsButton.new(playerGui: Instance): SettingsButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "SettingsButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.ButtonDisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets -- o MenuButtons troca no toque
	screen.Parent = playerGui

	local slot = ui.MenuButtons.SettingsSlot
	local button, face = SettingsElements.createTopbarButton("Settings", slot, screen)
	drawGear(face)
	MenuButtons.add(button, face, slot, screen)
	local keyboardConnection = KeyboardInput.observe(function(isKeyboard)
		screen.Enabled = not isKeyboard
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = { keyboardConnection },
	}, SettingsButton)
end

function SettingsButton.onPressed(self: SettingsButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function SettingsButton.Destroy(self: SettingsButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return SettingsButton
