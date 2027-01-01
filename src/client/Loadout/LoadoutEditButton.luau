--!strict
-- Linha de botões da tela de morte, centralizada na tela, com o botão provisório "Edit Loadout"
-- sempre na vaga da direita. A da esquerda é do "Revive", que pode aparecer e sumir sem mover o
-- outro. Junto da linha fica a contagem do respawn.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeathButtonsState = require(script.Parent.DeathButtonsState)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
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
	_countdownLabel: TextLabel,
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
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.BackgroundTransparency = 1
	row.Parent = parent

	return row
end

local function createCountdownLabel(row: Frame): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "RespawnCountdown"
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.TextColor3 = TEXT_COLOR
	label.TextSize = config.CountdownTextSize
	label.TextStrokeTransparency = 0
	label.Size = UDim2.fromOffset(config.CountdownSize.X, config.CountdownSize.Y)
	label.Visible = false
	label.Parent = row

	return label
end

-- No centro da linha, que é o da tela
local function placeCountdownLabel(label: TextLabel, isAbove: boolean)
	local edge = if isAbove then 0 else 1
	local gap = if isAbove then -config.CountdownGap else config.CountdownGap

	label.AnchorPoint = Vector2.new(0.5, 1 - edge)
	label.Position = UDim2.new(0.5, 0, edge, gap)
end

-- Cobre a linha e a contagem, para o "LEVEL UP!" desviar das duas
local function publishBounds(screen: ScreenGui, row: Frame, label: TextLabel)
	if not screen.Enabled then
		DeathButtonsState.setBounds(nil)
		return
	end

	local top = row.AbsolutePosition.Y
	local bottom = top + row.AbsoluteSize.Y
	if label.Visible then
		top = math.min(top, label.AbsolutePosition.Y)
		bottom = math.max(bottom, label.AbsolutePosition.Y + label.AbsoluteSize.Y)
	end

	local offset = screen.AbsolutePosition.Y
	DeathButtonsState.setBounds({ top = top - offset, bottom = bottom - offset })
end

function LoadoutEditButton.new(playerGui: Instance): LoadoutEditButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutEdit"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui
	-- Vale também para o "Revive", que entra na mesma linha
	MenuClickSound.watch(screen)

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

	local countdownLabel = createCountdownLabel(row)

	local connections = {
		TouchInput.observe(function(isTouch)
			local layout = if isTouch then config.Touch else config.Default
			row.Position = layout.Position
			row.Size = UDim2.fromOffset(layout.Size.X, layout.Size.Y)
			placeCountdownLabel(countdownLabel, layout.IsCountdownAbove)
		end),
	}

	local function publish()
		publishBounds(screen, row, countdownLabel)
	end
	table.insert(connections, screen:GetPropertyChangedSignal("Enabled"):Connect(publish))
	table.insert(connections, row:GetPropertyChangedSignal("AbsolutePosition"):Connect(publish))
	table.insert(connections, row:GetPropertyChangedSignal("AbsoluteSize"):Connect(publish))
	table.insert(connections, countdownLabel:GetPropertyChangedSignal("Visible"):Connect(publish))
	table.insert(
		connections,
		countdownLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(publish)
	)

	return setmetatable({
		_screen = screen,
		_row = row,
		_button = button,
		_countdownLabel = countdownLabel,
		_connections = connections,
	}, LoadoutEditButton)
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

-- Some quando o tempo acaba
function LoadoutEditButton.setCountdown(self: LoadoutEditButton, remainingSeconds: number)
	local label = self._countdownLabel
	local seconds = tostring(math.ceil(remainingSeconds))

	label.Text = (string.gsub(config.CountdownText, "{seconds}", seconds))
	label.Visible = remainingSeconds > 0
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
