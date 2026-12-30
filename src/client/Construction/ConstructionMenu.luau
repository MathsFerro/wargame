--!strict
-- Menu do martelo: anterior, nome e custo no meio, próxima. Sutil no teclado e destacado no
-- toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local settings = ConstructionConfig.Menu

type State = {
	_screen: ScreenGui,
	_bar: Frame,
	_previous: TextButton,
	_name: TextLabel,
	_next: TextButton,
	_connections: { RBXScriptConnection },
}

local ConstructionMenu = {}
ConstructionMenu.__index = ConstructionMenu

export type ConstructionMenu = typeof(setmetatable({} :: State, ConstructionMenu))

local function setupText(label: TextLabel | TextButton, parent: Instance)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = settings.TextColor
	label.TextStrokeTransparency = 0.5
	label.Parent = parent
end

local function createBar(parent: Instance): Frame
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -settings.BottomOffset)
	bar.BackgroundColor3 = settings.BackgroundColor
	bar.BorderSizePixel = 0
	bar.Parent = parent

	local corner = Instance.new("UICorner")
	corner.Parent = bar

	return bar
end

-- onStep recebe -1 para a anterior e 1 para a próxima
function ConstructionMenu.new(
	playerGui: Instance,
	onStep: (direction: number) -> ()
): ConstructionMenu
	local screen = Instance.new("ScreenGui")
	screen.Name = "ConstructionMenu"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local bar = createBar(ScreenScaleModule.createRoot(screen))
	local previous, name, nextButton =
		Instance.new("TextButton"), Instance.new("TextLabel"), Instance.new("TextButton")
	setupText(previous, bar)
	setupText(name, bar)
	setupText(nextButton, bar)
	nextButton.AnchorPoint = Vector2.new(1, 0)
	nextButton.Position = UDim2.fromScale(1, 0)

	local connections = {
		previous.Activated:Connect(function()
			onStep(-1)
		end),
		nextButton.Activated:Connect(function()
			onStep(1)
		end),
	}

	return setmetatable({
		_screen = screen,
		_bar = bar,
		_previous = previous,
		_name = name,
		_next = nextButton,
		_connections = connections,
	}, ConstructionMenu)
end

function ConstructionMenu.setStyle(self: ConstructionMenu, isTouch: boolean)
	local style = if isTouch then settings.Touch else settings.Keyboard
	self._bar.Size = UDim2.fromOffset(style.Width, style.Height)
	self._bar.BackgroundTransparency = style.BackgroundTransparency

	local buttonSize = UDim2.new(0, style.ButtonWidth, 1, 0)
	self._previous.Size = buttonSize
	self._next.Size = buttonSize
	self._previous.Text = if isTouch then "◀" else `‹ {settings.PreviousKey.Name}`
	self._next.Text = if isTouch then "▶" else `{settings.NextKey.Name} ›`
	self._name.Position = UDim2.fromOffset(style.ButtonWidth, 0)
	self._name.Size = UDim2.new(1, -style.ButtonWidth * 2, 1, 0)

	for _, label in { self._previous :: TextLabel | TextButton, self._name, self._next } do
		label.TextSize = style.TextSize
		label.TextTransparency = style.TextTransparency
	end
	local arrowColor = if isTouch then settings.AccentColor else settings.TextColor
	self._previous.TextColor3 = arrowColor
	self._next.TextColor3 = arrowColor
end

function ConstructionMenu.show(
	self: ConstructionMenu,
	construction: ConstructionConfig.Construction,
	canAfford: boolean
)
	self._name.Text = `{construction.DisplayName} · {construction.Cost}`
	self._name.TextColor3 = if canAfford then settings.TextColor else settings.MissingColor
end

function ConstructionMenu.setVisible(self: ConstructionMenu, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function ConstructionMenu.isVisible(self: ConstructionMenu): boolean
	return self._screen.Enabled
end

function ConstructionMenu.Destroy(self: ConstructionMenu)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return ConstructionMenu
