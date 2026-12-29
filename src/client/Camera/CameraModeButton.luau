--!strict
-- Botão provisório que alterna a câmera. Tem tela própria para continuar visível com a pá.

local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local BUTTON_TEXT = "View"
local BUTTON_SIZE = UDim2.fromOffset(60, 60)
-- Distância do canto inferior direito: à esquerda do botão de recarga
local BUTTON_POSITION = UDim2.new(1, -278, 1, -8)
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.5
local TEXT_COLOR = Color3.new(1, 1, 1)

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local CameraModeButton = {}
CameraModeButton.__index = CameraModeButton

export type CameraModeButton = typeof(setmetatable({} :: State, CameraModeButton))

local function createButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = BUTTON_TEXT
	button.AnchorPoint = Vector2.one
	button.Position = BUTTON_POSITION
	button.Size = BUTTON_SIZE
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.Font = Enum.Font.GothamBold
	button.Text = BUTTON_TEXT
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 16
	button.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button

	return button
end

function CameraModeButton.new(playerGui: Instance): CameraModeButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "CameraModeControls"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local button = createButton(screen)
	local touchConnection = TouchInput.observe(function(isTouch)
		button.Visible = isTouch
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = { touchConnection, TouchButtonLayout.observe(button, BUTTON_POSITION) },
	}, CameraModeButton)
end

function CameraModeButton.onPressed(self: CameraModeButton, callback: () -> ())
	local connection = self._button.Activated:Connect(function()
		callback()
	end)
	table.insert(self._connections, connection)
end

function CameraModeButton.setVisible(self: CameraModeButton, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function CameraModeButton.Destroy(self: CameraModeButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return CameraModeButton
