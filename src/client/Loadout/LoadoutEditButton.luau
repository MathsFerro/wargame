--!strict
-- Linha de botões da tela de morte, com o botão provisório "Edit Loadout" sempre na vaga da direita.
-- A da esquerda é do "Revive", que pode aparecer e sumir sem mover o outro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeathButtonsState = require(script.Parent.DeathButtonsState)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.DeathButtons

local BUTTON_TEXT = "Edit Loadout"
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

-- Cada botão ocupa uma metade da linha
LoadoutEditButton.SLOT_SIZE = UDim2.new(0.5, -config.Gap / 2, 1, 0)

-- O texto encolhe para caber: no toque, os botões são estreitos
function LoadoutEditButton.fitText(button: TextButton, maxTextSize: number, padding: number)
	button.TextScaled = true

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.Parent = button

	-- O limite vale em pixels da tela, sem passar pelo UIScale
	local connection = ScreenScaleModule.observe(function()
		constraint.MaxTextSize = maxTextSize * ScreenScaleModule.getScale()
	end)
	constraint.Destroying:Once(function()
		connection:Disconnect()
	end)

	local sides = Instance.new("UIPadding")
	sides.PaddingLeft = UDim.new(0, padding)
	sides.PaddingRight = UDim.new(0, padding)
	sides.Parent = button
end

local function createRow(parent: Instance): Frame
	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.AnchorPoint = Vector2.one
	row.BackgroundTransparency = 1
	row.Parent = parent

	return row
end

local function publishBounds(screen: ScreenGui, row: Frame)
	if not screen.Enabled then
		DeathButtonsState.setBounds(nil)
		return
	end

	local top = row.AbsolutePosition.Y - screen.AbsolutePosition.Y
	DeathButtonsState.setBounds({ top = top, bottom = top + row.AbsoluteSize.Y })
end

function LoadoutEditButton.new(playerGui: Instance): LoadoutEditButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutEdit"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local row = createRow(ScreenScaleModule.createRoot(screen, config.Touch.Size.Y))

	local button = Instance.new("TextButton")
	button.Name = "EditLoadout"
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.fromScale(1, 0)
	button.Size = LoadoutEditButton.SLOT_SIZE
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.FontFace = UiConfig.Font
	button.Text = BUTTON_TEXT
	button.TextColor3 = TEXT_COLOR
	-- Solta o cursor preso pela 1ª pessoa
	button.Modal = true
	button.Parent = row

	LoadoutEditButton.fitText(button, config.MaxTextSize, config.TextPadding)
	Instance.new("UICorner").Parent = button

	local connections = {
		TouchInput.observe(function(isTouch)
			local layout = if isTouch then config.Touch else config.Default
			row.Position = layout.Position
			row.Size = UDim2.fromOffset(layout.Size.X, layout.Size.Y)
		end),
	}

	local function publish()
		publishBounds(screen, row)
	end
	table.insert(connections, screen:GetPropertyChangedSignal("Enabled"):Connect(publish))
	table.insert(connections, row:GetPropertyChangedSignal("AbsolutePosition"):Connect(publish))
	table.insert(connections, row:GetPropertyChangedSignal("AbsoluteSize"):Connect(publish))

	return setmetatable(
		{ _screen = screen, _row = row, _button = button, _connections = connections },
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

-- A linha, com a vaga da esquerda livre, e a tela dela
function LoadoutEditButton.getRow(self: LoadoutEditButton): (Frame, ScreenGui)
	return self._row, self._screen
end

function LoadoutEditButton.setVisible(self: LoadoutEditButton, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function LoadoutEditButton.Destroy(self: LoadoutEditButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	DeathButtonsState.setBounds(nil)
	self._screen:Destroy()
end

return LoadoutEditButton
