--!strict
-- Linha do menu com um controle deslizante, para mouse e toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local menu = SettingsConfig.Menu

local ROW_HEIGHT = 52
local LABEL_HEIGHT = 20
local TRACK_HEIGHT = 6
local KNOB_SIZE = 18
local TEXT_SIZE = 16
local TRACK_TRANSPARENCY = 0.7

export type Options = {
	label: string,
	field: SettingsConfig.Field,
	order: number,
}

type State = {
	_field: SettingsConfig.Field,
	_row: Frame,
	_track: Frame,
	_fill: Frame,
	_knob: Frame,
	_valueLabel: TextLabel,
	_value: number,
	_dragInput: InputObject?,
	_connections: { RBXScriptConnection },
	_onChanged: (value: number) -> (),
	_onReleased: () -> (),
	_onDragChanged: (isDragging: boolean) -> (),
}

local SettingsSlider = {}
SettingsSlider.__index = SettingsSlider

export type SettingsSlider = typeof(setmetatable({} :: State, SettingsSlider))

local function createLabel(alignment: Enum.TextXAlignment, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, LABEL_HEIGHT)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = menu.TextColor
	label.TextSize = TEXT_SIZE
	label.TextXAlignment = alignment
	label.Parent = parent

	return label
end

local function createRounded(size: UDim2, color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame

	return frame
end

-- Área de toque mais alta que a barra, para o dedo acertar
local function createHitArea(parent: Instance): TextButton
	local hitArea = Instance.new("TextButton")
	hitArea.Name = "HitArea"
	hitArea.Position = UDim2.fromOffset(KNOB_SIZE / 2, LABEL_HEIGHT)
	hitArea.Size = UDim2.new(1, -KNOB_SIZE, 1, -LABEL_HEIGHT)
	hitArea.BackgroundTransparency = 1
	hitArea.Selectable = false
	hitArea.Text = ""
	hitArea.Parent = parent

	return hitArea
end

local function render(self: SettingsSlider)
	local field = self._field
	local alpha = (self._value - field.Min) / (field.Max - field.Min)
	self._fill.Size = UDim2.fromScale(alpha, 1)
	self._knob.Position = UDim2.fromScale(alpha, 0.5)
	self._valueLabel.Text = `{self._value}%`
end

local function dragTo(self: SettingsSlider, x: number)
	local track = self._track
	if track.AbsoluteSize.X <= 0 then
		return
	end

	local field = self._field
	local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
	local steps = math.round(alpha * (field.Max - field.Min) / field.Step)
	local value = field.Min + steps * field.Step
	if value == self._value then
		return
	end

	self._value = value
	render(self)
	self._onChanged(value)
end

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- O toque é acompanhado pelo próprio InputObject; o mouse manda o movimento em outro
local function isDragMovement(self: SettingsSlider, input: InputObject): boolean
	local dragInput = self._dragInput
	if not dragInput then
		return false
	end

	return input == dragInput
		or (
			dragInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		)
end

local function connect(self: SettingsSlider, hitArea: TextButton)
	local connections = self._connections
	table.insert(
		connections,
		hitArea.InputBegan:Connect(function(input)
			if isPress(input) and input.UserInputState == Enum.UserInputState.Begin then
				self._dragInput = input
				self._onDragChanged(true)
				dragTo(self, input.Position.X)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputChanged:Connect(function(input)
			if isDragMovement(self, input) then
				dragTo(self, input.Position.X)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input)
			local dragInput = self._dragInput
			local isMouseRelease = dragInput ~= nil
				and input.UserInputType == Enum.UserInputType.MouseButton1
				and dragInput.UserInputType == Enum.UserInputType.MouseButton1
			if input == dragInput or isMouseRelease then
				self:stopDrag()
			end
		end)
	)
	-- Fora da janela, o soltar do clique não chega
	table.insert(
		connections,
		UserInputService.WindowFocusReleased:Connect(function()
			self:stopDrag()
		end)
	)
end

function SettingsSlider.new(parent: Instance, options: Options): SettingsSlider
	local row = Instance.new("Frame")
	row.Name = options.label
	row.LayoutOrder = options.order
	row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	row.BackgroundTransparency = 1
	row.Parent = parent

	createLabel(Enum.TextXAlignment.Left, row).Text = options.label
	local hitArea = createHitArea(row)
	local track = createRounded(UDim2.new(1, 0, 0, TRACK_HEIGHT), menu.TextColor, hitArea)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromScale(0, 0.5)
	track.BackgroundTransparency = TRACK_TRANSPARENCY
	local knob = createRounded(UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE), menu.TextColor, track)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.ZIndex = 2

	local self = setmetatable({
		_field = options.field,
		_row = row,
		_track = track,
		_fill = createRounded(UDim2.fromScale(1, 1), menu.AccentColor, track),
		_knob = knob,
		_valueLabel = createLabel(Enum.TextXAlignment.Right, row),
		_value = options.field.Default,
		_dragInput = nil :: InputObject?,
		_connections = {} :: { RBXScriptConnection },
		_onChanged = function(_value: number) end,
		_onReleased = function() end,
		_onDragChanged = function(_isDragging: boolean) end,
	}, SettingsSlider)

	connect(self, hitArea)
	render(self)

	return self
end

function SettingsSlider.setValue(self: SettingsSlider, value: number)
	self._value = value
	render(self)
end

function SettingsSlider.stopDrag(self: SettingsSlider)
	if not self._dragInput then
		return
	end

	self._dragInput = nil
	self._onDragChanged(false)
	self._onReleased()
end

function SettingsSlider.onChanged(self: SettingsSlider, callback: (value: number) -> ())
	self._onChanged = callback
end

function SettingsSlider.onReleased(self: SettingsSlider, callback: () -> ())
	self._onReleased = callback
end

function SettingsSlider.onDragChanged(self: SettingsSlider, callback: (isDragging: boolean) -> ())
	self._onDragChanged = callback
end

function SettingsSlider.Destroy(self: SettingsSlider)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._row:Destroy()
end

return SettingsSlider
