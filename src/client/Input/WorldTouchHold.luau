--!strict
-- O dedo segurado no mundo. No toque, o Tool.Activated só sai ao soltar um toque curto, então
-- quem precisa saber que o dedo está na tela pergunta aqui. Arrastar antes do tempo é girar a
-- câmera, e não conta; depois que começou, o dedo pode arrastar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.ActionLock)
local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

-- O Activated do toque que acabou de soltar pode chegar logo depois, em segundos
local RELEASE_WINDOW = 0.1
-- Área do analógico dinâmico nos PlayerScripts do Roblox
local THUMBSTICK_FRAME_NAME = "DynamicThumbstickFrame"

type State = {
	_touch: InputObject?,
	_startPosition: Vector3,
	_timer: thread?,
	_isHolding: boolean,
	_releasedAt: number,
	_onStart: () -> (),
	_onStop: () -> (),
	_connections: { RBXScriptConnection },
}

local WorldTouchHold = {}
WorldTouchHold.__index = WorldTouchHold

export type WorldTouchHold = typeof(setmetatable({} :: State, WorldTouchHold))

-- O analógico não marca o toque como processado, e um polegar parado nele cavaria
local function isOnThumbstick(position: Vector3): boolean
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return false
	end

	for _, object in playerGui:GetGuiObjectsAtPosition(position.X, position.Y) do
		if object.Name == THUMBSTICK_FRAME_NAME then
			return true
		end
	end

	return false
end

local function release(self: State)
	self._touch = nil
	local timer = self._timer
	if timer then
		self._timer = nil
		task.cancel(timer)
	end
	if self._isHolding then
		self._isHolding = false
		self._onStop()
	end
end

local function press(self: State, touch: InputObject)
	self._touch = touch
	self._startPosition = touch.Position
	self._timer = task.delay(TouchButtonConfig.WorldHoldDelay, function()
		self._timer = nil
		self._isHolding = true
		self._onStart()
	end)
end

local function connect(self: State): { RBXScriptConnection }
	return {
		-- Botões e pulo chegam como processados pela interface
		UserInputService.InputBegan:Connect(function(input, isGameProcessed)
			local isWorldTouch = input.UserInputType == Enum.UserInputType.Touch
				and not isGameProcessed
			if not isWorldTouch or self._touch or ActionLock.isLocked() then
				return
			end
			if not isOnThumbstick(input.Position) then
				press(self, input)
			end
		end),
		UserInputService.InputChanged:Connect(function(input)
			if input ~= self._touch or self._isHolding then
				return
			end
			local distance = (input.Position - self._startPosition).Magnitude
			if distance > TouchButtonConfig.WorldHoldTolerance then
				release(self)
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			if input ~= self._touch then
				return
			end
			if self._isHolding then
				self._releasedAt = os.clock()
			end
			release(self)
		end),
		-- Fora da janela, o soltar do dedo não chega
		UserInputService.WindowFocusReleased:Connect(function()
			release(self)
		end),
		ActionLock.onLocked(function()
			release(self)
		end),
	}
end

-- onStart sai quando o dedo passa do tempo parado; onStop, quando ele solta ou um menu abre
function WorldTouchHold.new(onStart: () -> (), onStop: () -> ()): WorldTouchHold
	local state: State = {
		_touch = nil,
		_startPosition = Vector3.zero,
		_timer = nil,
		_isHolding = false,
		_releasedAt = -math.huge,
		_onStart = onStart,
		_onStop = onStop,
		_connections = {},
	}
	state._connections = connect(state)

	return setmetatable(state, WorldTouchHold)
end

function WorldTouchHold.isHolding(self: WorldTouchHold): boolean
	return self._isHolding
end

-- O Activated deste dedo não vale: segurar já o tratou
function WorldTouchHold.isHandlingTouch(self: WorldTouchHold): boolean
	return self._isHolding or os.clock() - self._releasedAt < RELEASE_WINDOW
end

function WorldTouchHold.Destroy(self: WorldTouchHold)
	release(self)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return WorldTouchHold
