--!strict
-- Botão provisório de ligar e desligar no toque. Tem tela própria para continuar visível sem
-- arma na mão.

local TouchButtonLayout = require(script.Parent.TouchButtonLayout)
local TouchInput = require(script.Parent.TouchInput)

local BUTTON_SIZE = UDim2.fromOffset(60, 60)
local OFF_COLOR = Color3.new(0, 0, 0)
local ON_COLOR = Color3.new(1, 1, 1)
local BUTTON_TRANSPARENCY = 0.5

export type Options = {
	text: string,
	screenName: string,
	position: UDim2, -- no tablet, a partir do canto inferior direito
}

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
	_isAlive: boolean,
	_isShown: boolean,
}

local ToggleButton = {}
ToggleButton.__index = ToggleButton

export type ToggleButton = typeof(setmetatable({} :: State, ToggleButton))

local function createButton(options: Options, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = options.text
	button.AnchorPoint = Vector2.one
	button.Position = options.position
	button.Size = BUTTON_SIZE
	button.BackgroundColor3 = OFF_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.Font = Enum.Font.GothamBold
	button.Text = options.text
	button.TextColor3 = ON_COLOR
	button.TextSize = 16
	button.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button

	return button
end

function ToggleButton.new(playerGui: Instance, options: Options): ToggleButton
	local screen = Instance.new("ScreenGui")
	screen.Name = options.screenName
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local button = createButton(options, screen)
	local touchConnection = TouchInput.observe(function(isTouch)
		button.Visible = isTouch
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = { touchConnection, TouchButtonLayout.observe(button, options.position) },
		_isAlive = false,
		_isShown = true,
	}, ToggleButton)
end

function ToggleButton.onPressed(self: ToggleButton, callback: () -> ())
	local connection = self._button.Activated:Connect(function()
		callback()
	end)
	table.insert(self._connections, connection)
end

-- Ligado, as cores se invertem
function ToggleButton.setOn(self: ToggleButton, isOn: boolean)
	self._button.BackgroundColor3 = if isOn then ON_COLOR else OFF_COLOR
	self._button.TextColor3 = if isOn then OFF_COLOR else ON_COLOR
end

function ToggleButton.setAlive(self: ToggleButton, isAlive: boolean)
	self._isAlive = isAlive
	self._screen.Enabled = isAlive and self._isShown
end

-- Para quem esconde o botão com o jogador vivo
function ToggleButton.setShown(self: ToggleButton, isShown: boolean)
	self._isShown = isShown
	self._screen.Enabled = self._isAlive and isShown
end

function ToggleButton.Destroy(self: ToggleButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return ToggleButton
