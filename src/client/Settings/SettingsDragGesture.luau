--!strict
-- Gesto sobre a barra de um controle: arrastar na horizontal ajusta, um toque simples salta para o
-- ponto e um deslize na vertical não mexe no valor, para a lista rolar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local menu = SettingsConfig.Menu

export type Handlers = {
	onMove: (x: number) -> (), -- ponto escolhido, no arraste ou no toque simples
	onDragChanged: (isDragging: boolean) -> (),
	onReleased: () -> (),
}

type State = {
	_handlers: Handlers,
	_pressInput: InputObject?,
	_pressPosition: Vector3,
	_isDragging: boolean,
	_connections: { RBXScriptConnection },
}

local SettingsDragGesture = {}
SettingsDragGesture.__index = SettingsDragGesture

export type SettingsDragGesture = typeof(setmetatable({} :: State, SettingsDragGesture))

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- O toque é acompanhado pelo próprio InputObject; o mouse manda o movimento e o soltar em outros
local function isSamePointer(self: SettingsDragGesture, input: InputObject): boolean
	local pressInput = self._pressInput
	if not pressInput then
		return false
	end

	return input == pressInput
		or (
			pressInput.UserInputType == Enum.UserInputType.MouseButton1
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		)
end

local function move(self: SettingsDragGesture, position: Vector3)
	if not self._isDragging then
		local delta = position - self._pressPosition
		if math.max(math.abs(delta.X), math.abs(delta.Y)) < menu.DragThreshold then
			return
		end
		if math.abs(delta.Y) >= math.abs(delta.X) then
			self._pressInput = nil
			return
		end

		self._isDragging = true
		self._handlers.onDragChanged(true)
	end

	self._handlers.onMove(position.X)
end

local function release(self: SettingsDragGesture, input: InputObject)
	-- Soltou sem arrastar: é um toque simples, a menos que o sistema o tenha cancelado
	if not self._isDragging and input.UserInputState ~= Enum.UserInputState.Cancel then
		self._handlers.onMove(input.Position.X)
	end
	self:stop()
end

local function connect(self: SettingsDragGesture, hitArea: GuiObject)
	local connections = self._connections
	table.insert(
		connections,
		hitArea.InputBegan:Connect(function(input)
			if isPress(input) and input.UserInputState == Enum.UserInputState.Begin then
				self._pressInput = input
				self._pressPosition = input.Position
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputChanged:Connect(function(input)
			if isSamePointer(self, input) then
				move(self, input.Position)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input)
			if isSamePointer(self, input) then
				release(self, input)
			end
		end)
	)
	-- Fora da janela, o soltar do clique não chega
	table.insert(
		connections,
		UserInputService.WindowFocusReleased:Connect(function()
			self:stop()
		end)
	)
end

function SettingsDragGesture.new(hitArea: GuiObject, handlers: Handlers): SettingsDragGesture
	local self = setmetatable({
		_handlers = handlers,
		_pressInput = nil :: InputObject?,
		_pressPosition = Vector3.zero,
		_isDragging = false,
		_connections = {} :: { RBXScriptConnection },
	}, SettingsDragGesture)
	connect(self, hitArea)

	return self
end

-- Encerra o gesto em andamento sem escolher um ponto novo
function SettingsDragGesture.stop(self: SettingsDragGesture)
	if not self._pressInput then
		return
	end

	self._pressInput = nil
	if self._isDragging then
		self._isDragging = false
		self._handlers.onDragChanged(false)
	end
	self._handlers.onReleased()
end

function SettingsDragGesture.Destroy(self: SettingsDragGesture)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return SettingsDragGesture
