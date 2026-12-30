--!strict
-- Aviso em texto que some sozinho. Um aviso novo substitui o anterior e reinicia o tempo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

type State = {
	_screen: ScreenGui,
	_label: TextLabel,
	_hideThread: thread?,
}

local Notification = {}
Notification.__index = Notification

export type Notification = typeof(setmetatable({} :: State, Notification))

local function createLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, NotificationConfig.VerticalScale)
	label.Size = UDim2.fromOffset(NotificationConfig.Width, NotificationConfig.Height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = NotificationConfig.TextSize
	label.TextColor3 = NotificationConfig.TextColor
	label.TextStrokeColor3 = NotificationConfig.StrokeColor
	label.TextStrokeTransparency = NotificationConfig.StrokeTransparency
	label.TextWrapped = true
	label.Parent = parent

	return label
end

function Notification.new(playerGui: Instance): Notification
	local screen = Instance.new("ScreenGui")
	screen.Name = "Notification"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	return setmetatable({
		_screen = screen,
		_label = createLabel(ScreenScaleModule.createRoot(screen)),
		_hideThread = nil :: thread?,
	}, Notification)
end

local sharedNotification: Notification? = nil

-- O aviso de todas as features: ficam no mesmo lugar, e separados se sobreporiam
function Notification.getShared(playerGui: Instance): Notification
	local notification = sharedNotification or Notification.new(playerGui)
	sharedNotification = notification

	return notification
end

local function cancelHide(self: Notification)
	if self._hideThread then
		task.cancel(self._hideThread)
		self._hideThread = nil
	end
end

function Notification.show(self: Notification, text: string)
	cancelHide(self)
	self._label.Text = text
	self._screen.Enabled = true
	self._hideThread = task.delay(NotificationConfig.Duration, function()
		self._hideThread = nil
		self._screen.Enabled = false
	end)
end

function Notification.hide(self: Notification)
	cancelHide(self)
	self._screen.Enabled = false
end

function Notification.Destroy(self: Notification)
	cancelHide(self)
	self._screen:Destroy()
end

return Notification
