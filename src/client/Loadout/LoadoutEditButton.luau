--!strict
-- Linha de botões da tela de morte, com o botão provisório "Edit Loadout". O "Revive" entra ao lado
-- dele, e a linha continua centralizada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local BUTTON_TEXT = "Edit Loadout"
local BUTTON_SIZE = UDim2.fromOffset(200, 50)
local ROW_SIZE = UDim2.new(1, 0, 0, 50)
-- Acima da barra de itens do Roblox
local ROW_POSITION = UDim2.new(0.5, 0, 1, -100)
local ROW_GAP = 12
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.4
local TEXT_COLOR = Color3.new(1, 1, 1)

type State = {
	_screen: ScreenGui,
	_row: Frame,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutEditButton = {}
LoadoutEditButton.__index = LoadoutEditButton

export type LoadoutEditButton = typeof(setmetatable({} :: State, LoadoutEditButton))

local function createRow(parent: Instance): Frame
	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position = ROW_POSITION
	row.Size = ROW_SIZE
	row.BackgroundTransparency = 1
	row.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, ROW_GAP)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row

	return row
end

function LoadoutEditButton.new(playerGui: Instance): LoadoutEditButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutEdit"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local row = createRow(ScreenScaleModule.createRoot(screen))

	local button = Instance.new("TextButton")
	button.Name = "EditLoadout"
	button.LayoutOrder = 1
	button.Size = BUTTON_SIZE
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.Font = Enum.Font.GothamBold
	button.Text = BUTTON_TEXT
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 20
	-- Solta o cursor preso pela 1ª pessoa
	button.Modal = true
	button.Parent = row

	Instance.new("UICorner").Parent = button

	return setmetatable(
		{ _screen = screen, _row = row, _button = button, _connections = {} },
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

-- Onde entram os outros botões da tela de morte, ordenados pela LayoutOrder
function LoadoutEditButton.getRow(self: LoadoutEditButton): Frame
	return self._row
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
