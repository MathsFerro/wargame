--!strict
-- Botão do menu, na barra do topo: engrenagem desenhada por código e a tecla que o abre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KeyboardInput = require(script.Parent.Parent.Input.KeyboardInput)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)

local menu = SettingsConfig.Menu

local LEFT_MARGIN = 4
local GEAR_SIZE = 24
local TOOTH_WIDTH = 5
local TOOTH_COUNT = 4 -- cada barra cruza o centro e forma dois dentes
local DISC_SIZE = 18
local HOLE_SIZE = 8
local KEY_SIZE = 14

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
	local hole = createShape(Vector2.one * HOLE_SIZE, menu.HeaderColor, parent)
	hole.ZIndex = 2
	round(hole)
end

local function createKeyLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Key"
	label.AnchorPoint = Vector2.one
	label.Position = UDim2.new(1, -2, 1, -1)
	label.Size = UDim2.fromOffset(KEY_SIZE, KEY_SIZE)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.Text = menu.ToggleKey.Name
	label.TextColor3 = menu.AccentColor
	label.TextSize = KEY_SIZE - 2
	label.ZIndex = 3
	label.Parent = parent

	return label
end

local function createButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Settings"
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, LEFT_MARGIN, 0.5, 0)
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

function SettingsButton.new(playerGui: Instance): SettingsButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "SettingsButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- A faixa livre da barra do topo, ao lado dos botões do Roblox
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	screen.Parent = playerGui

	local button = createButton(screen)
	drawGear(button)
	local keyLabel = createKeyLabel(button)
	local keyboardConnection = KeyboardInput.observe(function(isKeyboard)
		keyLabel.Visible = isKeyboard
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
