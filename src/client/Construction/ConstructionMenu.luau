--!strict
-- Menu do martelo: anterior, nome e custo no meio, próxima, nos blocos do placar e do widget de
-- XP, logo acima da barra de itens. Sutil no teclado e destacado no toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local HudBox = require(script.Parent.Parent.Hud.HudBox)
local InventoryHudLayout = require(script.Parent.Parent.Inventory.InventoryHudLayout)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local CROUCH_BUTTON = "Crouch"

local settings = ConstructionConfig.Menu
local box = UiConfig.HudBox
-- As setas levam o amarelo escurecido do bloco de nível
local ARROW_COLOR = SettingsConfig.Menu.AccentColor:Lerp(Color3.new(), box.Shade)

type State = {
	_screen: ScreenGui,
	_bar: Frame,
	_isTouch: boolean,
	_previousBox: Frame,
	_previous: TextButton,
	_nameBox: Frame,
	_name: TextLabel,
	_nextBox: Frame,
	_next: TextButton,
	_connections: { RBXScriptConnection },
}

local ConstructionMenu = {}
ConstructionMenu.__index = ConstructionMenu

export type ConstructionMenu = typeof(setmetatable({} :: State, ConstructionMenu))

local function createBar(parent: Instance): Frame
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.BackgroundTransparency = 1
	bar.Parent = parent

	return bar
end

local function createArrow(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.FontFace = UiConfig.Font
	button.TextColor3 = SettingsConfig.Menu.TextColor
	button.TextStrokeTransparency = box.TextStrokeTransparency
	button.Parent = parent

	return button
end

-- Centralizado. No toque, em tela estreita, desliza para a esquerda até não passar sob o "Crouch"
local function placeBar(screen: ScreenGui, bar: Frame, isTouch: boolean)
	-- A barra de itens tem fator próprio no celular: a distância é medida nos pixels dela
	local ownScale = ScreenScaleModule.getTouchScale(settings.Touch.Height)
	local bottom = InventoryHudLayout.getTop() / ownScale + settings.InventoryGap
	local shift = 0
	if isTouch then
		local style = settings.Touch
		local scale = ScreenScaleModule.getTouchScale(style.Height)
		local width = screen.AbsoluteSize.X
		local limit = width - TouchButtonLayout.getReach(CROUCH_BUTTON) - style.ButtonGap
		shift = math.min(limit - (width + style.Width * scale) / 2, 0) / scale
	end

	bar.Position = UDim2.new(0.5, shift, 1, -bottom)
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

	local bar = createBar(ScreenScaleModule.createRoot(screen, settings.Touch.Height))
	local previousBox = HudBox.createBox(bar, 0, 0, ARROW_COLOR)
	local nameBox = HudBox.createBox(bar, 0, 0, box.Color)
	local nextBox = HudBox.createBox(bar, 0, 0, ARROW_COLOR)
	nextBox.AnchorPoint = Vector2.new(1, 0)
	nextBox.Position = UDim2.fromScale(1, 0)
	local previous, nextButton = createArrow(previousBox), createArrow(nextBox)
	local name = HudBox.createText(nameBox, settings.Keyboard.TextSize)

	local connections = {
		previous.Activated:Connect(function()
			onStep(-1)
		end),
		nextButton.Activated:Connect(function()
			onStep(1)
		end),
	}

	local self = setmetatable({
		_screen = screen,
		_bar = bar,
		_isTouch = false,
		_previousBox = previousBox,
		_previous = previous,
		_nameBox = nameBox,
		_name = name,
		_nextBox = nextBox,
		_next = nextButton,
		_connections = connections,
	}, ConstructionMenu)

	local function place()
		placeBar(screen, bar, self._isTouch)
	end
	table.insert(connections, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	table.insert(connections, ScreenScaleModule.observe(place))

	return self
end

function ConstructionMenu.setStyle(self: ConstructionMenu, isTouch: boolean)
	local style = if isTouch then settings.Touch else settings.Keyboard
	self._bar.Size = UDim2.fromOffset(style.Width, style.Height)

	local arrowSize = UDim2.fromOffset(style.ButtonWidth, style.Height)
	self._previousBox.Size = arrowSize
	self._nextBox.Size = arrowSize
	self._previous.Text = if isTouch then "◀" else `‹ {settings.PreviousKey.Name}`
	self._next.Text = if isTouch then "▶" else `{settings.NextKey.Name} ›`
	local inset = style.ButtonWidth + box.Gap
	self._nameBox.Position = UDim2.fromOffset(inset, 0)
	self._nameBox.Size = UDim2.new(1, -inset * 2, 0, style.Height)

	for _, label in { self._previous :: TextLabel | TextButton, self._name, self._next } do
		label.TextSize = style.TextSize
	end
	self._isTouch = isTouch
	placeBar(self._screen, self._bar, isTouch)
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
