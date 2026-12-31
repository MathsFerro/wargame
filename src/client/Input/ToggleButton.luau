--!strict
-- Botão de toque de ligar e desligar. Tem tela própria para continuar visível sem arma na mão.

local TouchButtonLayout = require(script.Parent.TouchButtonLayout)
local TouchInput = require(script.Parent.TouchInput)
local createRoundButton = require(script.Parent.createRoundButton)

export type Options = {
	name: string, -- do botão, que escolhe a aparência em TouchButtonConfig
	screenName: string,
}

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_paint: (isOn: boolean) -> (),
	_connections: { RBXScriptConnection },
	_isAlive: boolean,
	_isShown: boolean,
}

local ToggleButton = {}
ToggleButton.__index = ToggleButton

export type ToggleButton = typeof(setmetatable({} :: State, ToggleButton))

function ToggleButton.new(playerGui: Instance, options: Options): ToggleButton
	local screen = Instance.new("ScreenGui")
	screen.Name = options.screenName
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local button, paint = createRoundButton(options.name, screen)
	local touchConnection = TouchInput.observe(function(isTouch)
		button.Visible = isTouch
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_paint = paint,
		_connections = { touchConnection, TouchButtonLayout.observe(button) },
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

function ToggleButton.setOn(self: ToggleButton, isOn: boolean)
	self._paint(isOn)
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
