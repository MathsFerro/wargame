--!strict
-- Controle deslizante do menu, com botões − e +, para mouse e toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsDragGesture = require(script.Parent.SettingsDragGesture)
local SettingsSliderRow = require(script.Parent.SettingsSliderRow)

export type Options = {
	text: SettingsConfig.Text,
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
	_gesture: SettingsDragGesture.SettingsDragGesture?,
	_connections: { RBXScriptConnection },
	_onChanged: (value: number) -> (),
	_onReleased: () -> (),
	_onDragChanged: (isDragging: boolean) -> (),
}

local SettingsSlider = {}
SettingsSlider.__index = SettingsSlider

export type SettingsSlider = typeof(setmetatable({} :: State, SettingsSlider))

local function render(self: SettingsSlider)
	local field = self._field
	local alpha = (self._value - field.Min) / (field.Max - field.Min)
	self._fill.Size = UDim2.fromScale(alpha, 1)
	self._knob.Position = UDim2.fromScale(alpha, 0.5)
	self._valueLabel.Text = `{self._value}%`
end

-- Um ajuste feito pelo jogador. Devolve false se o valor não mudou
local function change(self: SettingsSlider, value: number): boolean
	if value == self._value then
		return false
	end

	self._value = value
	render(self)
	self._onChanged(value)

	return true
end

-- Um toque em − (-1) ou + (1) é um ajuste completo: muda e já salva
local function nudge(self: SettingsSlider, direction: number)
	local field = self._field
	local value = self._value + direction * field.ButtonStep
	if change(self, math.clamp(value, field.Min, field.Max)) then
		self._onReleased()
	end
end

local function dragTo(self: SettingsSlider, x: number)
	local track = self._track
	if track.AbsoluteSize.X <= 0 then
		return
	end

	local field = self._field
	local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
	local steps = math.round(alpha * (field.Max - field.Min) / field.Step)
	change(self, field.Min + steps * field.Step)
end

local function connect(self: SettingsSlider, view: SettingsSliderRow.View)
	for direction, button in { [-1] = view.decrease, [1] = view.increase } do
		table.insert(
			self._connections,
			button.Activated:Connect(function()
				nudge(self, direction)
			end)
		)
	end

	self._gesture = SettingsDragGesture.new(view.hitArea, {
		onMove = function(x: number)
			dragTo(self, x)
		end,
		onDragChanged = function(isDragging: boolean)
			self._onDragChanged(isDragging)
		end,
		onReleased = function()
			self._onReleased()
		end,
	})
end

function SettingsSlider.new(parent: Instance, options: Options): SettingsSlider
	local view = SettingsSliderRow.create(parent, options.text)
	view.row.LayoutOrder = options.order

	local self = setmetatable({
		_field = options.field,
		_row = view.row,
		_track = view.track,
		_fill = view.fill,
		_knob = view.knob,
		_valueLabel = view.valueLabel,
		_value = options.field.Default,
		_gesture = nil :: SettingsDragGesture.SettingsDragGesture?,
		_connections = {} :: { RBXScriptConnection },
		_onChanged = function(_value: number) end,
		_onReleased = function() end,
		_onDragChanged = function(_isDragging: boolean) end,
	}, SettingsSlider)

	connect(self, view)
	render(self)

	return self
end

function SettingsSlider.setValue(self: SettingsSlider, value: number)
	self._value = value
	render(self)
end

function SettingsSlider.stopDrag(self: SettingsSlider)
	if self._gesture then
		self._gesture:stop()
	end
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
	if self._gesture then
		self._gesture:Destroy()
	end
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._row:Destroy()
end

return SettingsSlider
