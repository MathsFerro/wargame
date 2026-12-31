--!strict
-- Botão provisório que alterna a câmera. Tem tela própria para continuar visível com a pá.

local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local createRoundButton = require(script.Parent.Parent.Input.createRoundButton)

local BUTTON_NAME = "View"

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local CameraModeButton = {}
CameraModeButton.__index = CameraModeButton

export type CameraModeButton = typeof(setmetatable({} :: State, CameraModeButton))

function CameraModeButton.new(playerGui: Instance): CameraModeButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "CameraModeControls"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local button = createRoundButton(BUTTON_NAME, screen)
	local touchConnection = TouchInput.observe(function(isTouch)
		button.Visible = isTouch
	end)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = { touchConnection, TouchButtonLayout.observe(button) },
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
