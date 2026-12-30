--!strict
-- Botão provisório "Edit Loadout", mostrado durante a morte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local BUTTON_TEXT = "Edit Loadout"
local BUTTON_SIZE = UDim2.fromOffset(200, 50)
-- Acima da barra de itens do Roblox
local BUTTON_POSITION = UDim2.new(0.5, 0, 1, -100)
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.4
local TEXT_COLOR = Color3.new(1, 1, 1)

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutEditButton = {}
LoadoutEditButton.__index = LoadoutEditButton

export type LoadoutEditButton = typeof(setmetatable({} :: State, LoadoutEditButton))

function LoadoutEditButton.new(playerGui: Instance): LoadoutEditButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutEdit"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local button = Instance.new("TextButton")
	button.Name = "EditLoadout"
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = BUTTON_POSITION
	button.Size = BUTTON_SIZE
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.Font = Enum.Font.GothamBold
	button.Text = BUTTON_TEXT
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 20
	-- Solta o cursor preso pela 1ª pessoa
	button.Modal = true
	button.Parent = ScreenScaleModule.createRoot(screen)

	Instance.new("UICorner").Parent = button

	return setmetatable(
		{ _screen = screen, _button = button, _connections = {} },
		LoadoutEditButton
	)
end

function LoadoutEditButton.onPressed(self: LoadoutEditButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutEditButton.setVisible(self: LoadoutEditButton, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function LoadoutEditButton.Destroy(self: LoadoutEditButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return LoadoutEditButton
