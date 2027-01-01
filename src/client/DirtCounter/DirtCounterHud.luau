--!strict
-- Terra no HUD: o cubo à esquerda, a quantidade à direita e o "+N". Nenhum elemento é botão nem
-- Active, então o toque passa por eles.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtCounterConfig = require(ReplicatedStorage.Shared.DirtCounterConfig)
local HudRow = require(script.Parent.Parent.Hud.HudRow)
local HudRowConfig = require(ReplicatedStorage.Shared.HudRowConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local createDirtCubeIcon = require(script.Parent.createDirtCubeIcon)

local CONFIG = DirtCounterConfig

type State = {
	_screen: ScreenGui,
	_connections: { RBXScriptConnection },
	_container: Frame,
	_ownScale: UIScale,
	_number: TextLabel,
	_gain: TextLabel,
	_pulse: SpringModule.Spring<number>,
	_flash: SpringModule.Spring<Color3>,
	_rise: SpringModule.Spring<number>,
	_isGainAside: boolean,
}

local DirtCounterHud = {}
DirtCounterHud.__index = DirtCounterHud

export type DirtCounterHud = typeof(setmetatable({} :: State, DirtCounterHud))

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.AnchorPoint = Vector2.new(0, 1)
	container.Size = UDim2.fromOffset(HudRow.WIDTH, HudRowConfig.IconSize)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

local function createIcon(parent: Instance)
	local viewport = createDirtCubeIcon()
	viewport.AnchorPoint = Vector2.new(0, 0.5)
	viewport.Position = UDim2.fromScale(0, 0.5)
	viewport.Size = UDim2.fromOffset(HudRowConfig.IconSize, HudRowConfig.IconSize)
	viewport.Parent = parent
end

-- Encostado à direita do contêiner. Âncora à esquerda, para o pulso crescer a partir do ícone
local function createText(name: string, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(1, -HudRowConfig.TextWidth, 0.5, 0)
	label.Size = UDim2.new(0, HudRowConfig.TextWidth, 1, 0)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.TextColor3 = CONFIG.TextColor
	label.TextSize = HudRowConfig.TextSize
	label.TextStrokeTransparency = CONFIG.TextStrokeTransparency
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = parent

	return label
end

-- Acima da quantidade, de onde sobe
local function createGain(parent: Instance): TextLabel
	local label = createText("Gain", parent)
	label.AnchorPoint = Vector2.new(0, 1)
	label.TextColor3 = CONFIG.GainColor
	label.Visible = false

	return label
end

local function getGainPosition(self: DirtCounterHud, progress: number): UDim2
	if self._isGainAside then
		return UDim2.new(1, CONFIG.AsideGainGap, 1, -CONFIG.AsideGainRise * progress)
	end

	return UDim2.new(1, -HudRowConfig.TextWidth, 0, -CONFIG.GainRise * progress)
end

local function bindSprings(self: DirtCounterHud)
	local scale = Instance.new("UIScale")
	scale.Parent = self._number
	self._pulse:Bind(function(value)
		scale.Scale = value
	end)

	self._flash:Bind(function(color)
		self._number.TextColor3 = color
	end)

	local gain = self._gain
	self._rise:Bind(function(progress)
		local fade = math.clamp(progress, 0, 1)
		gain.Position = getGainPosition(self, fade)
		gain.TextTransparency = fade
		gain.TextStrokeTransparency = math.max(fade, CONFIG.TextStrokeTransparency)
		gain.Visible = fade < 1
	end)
end

function DirtCounterHud.new(playerGui: Instance): DirtCounterHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "DirtCounter"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local container = createContainer(ScreenScaleModule.createRoot(screen))

	createIcon(container)

	local ownScale = Instance.new("UIScale")
	ownScale.Parent = container

	local self = setmetatable({
		_screen = screen,
		_connections = {} :: { RBXScriptConnection },
		_container = container,
		_ownScale = ownScale,
		_number = createText("Number", container),
		_gain = createGain(container),
		_pulse = SpringModule.new(1, CONFIG.PulseSpring),
		_flash = SpringModule.new(CONFIG.TextColor, CONFIG.FlashSpring),
		_rise = SpringModule.new(1, CONFIG.GainSpring),
		_isGainAside = false,
	}, DirtCounterHud)
	bindSprings(self)

	return self
end

-- Encostada na margem esquerda, a partir da base da tela
function DirtCounterHud.place(self: DirtCounterHud, bottomOffset: number, ownScale: number)
	self._ownScale.Scale = ownScale
	self._container.Position = UDim2.new(0, CONFIG.LeftMargin, 1, -bottomOffset)
end

-- A área segura, a mesma em que os outros elementos do HUD se posicionam
function DirtCounterHud.getScreenSize(self: DirtCounterHud): Vector2
	return self._screen.AbsoluteSize
end

-- Chama quando muda a área segura ou o fator, que não têm ordem garantida entre si
function DirtCounterHud.onScreenSizeChanged(self: DirtCounterHud, callback: () -> ())
	local areaChanged = self._screen:GetPropertyChangedSignal("AbsoluteSize")
	table.insert(self._connections, areaChanged:Connect(callback))
	table.insert(self._connections, ScreenScaleModule.observe(callback))
end

function DirtCounterHud.setCount(self: DirtCounterHud, count: number, limit: number)
	self._number.Text = `{count}/{limit}`
end

function DirtCounterHud.playGain(self: DirtCounterHud, amount: number)
	self._gain.Text = `+{amount}`
	self._flash:SetPosition(CONFIG.TextColor)
	self._pulse:Impulse(CONFIG.GainImpulse)
	self._rise:SetPosition(0)
end

function DirtCounterHud.playSpend(self: DirtCounterHud)
	self._flash:SetPosition(CONFIG.SpendColor)
	self._pulse:Impulse(CONFIG.SpendImpulse)
end

-- Volta ao repouso, sem animação em andamento
function DirtCounterHud.reset(self: DirtCounterHud)
	self._pulse:SetPosition(1)
	self._flash:SetPosition(CONFIG.TextColor)
	self._rise:SetPosition(1)
end

-- Para o que é empilhado sobre a terra e a acompanha
function DirtCounterHud.getContainer(self: DirtCounterHud): Frame
	return self._container
end

-- Com o lugar acima da terra ocupado, o "+N" sai ao lado
function DirtCounterHud.setGainAside(self: DirtCounterHud, isAside: boolean)
	self._isGainAside = isAside
end

function DirtCounterHud.setVisible(self: DirtCounterHud, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function DirtCounterHud.Destroy(self: DirtCounterHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._pulse:Destroy()
	self._flash:Destroy()
	self._rise:Destroy()
	self._screen:Destroy()
end

return DirtCounterHud
