--!strict
-- Terra no HUD: o cubo à esquerda, a quantidade à direita e o "+N". Nenhum elemento é botão nem
-- Active, então o toque passa por eles.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtCounterConfig = require(ReplicatedStorage.Shared.DirtCounterConfig)
local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local HudRow = require(script.Parent.Parent.Hud.HudRow)
local HudRowConfig = require(ReplicatedStorage.Shared.HudRowConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local CONFIG = DirtCounterConfig

type State = {
	_screen: ScreenGui,
	_container: Frame,
	_number: TextLabel,
	_gain: TextLabel,
	_pulse: SpringModule.Spring<number>,
	_flash: SpringModule.Spring<Color3>,
	_rise: SpringModule.Spring<number>,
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
	local settings = CONFIG.Icon
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Icon"
	viewport.AnchorPoint = Vector2.new(0, 0.5)
	viewport.Position = UDim2.fromScale(0, 0.5)
	viewport.Size = UDim2.fromOffset(HudRowConfig.IconSize, HudRowConfig.IconSize)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = settings.Ambient
	viewport.LightColor = settings.LightColor
	viewport.LightDirection = settings.LightDirection

	local cube = Instance.new("Part")
	cube.Size = Vector3.one
	cube.Color = DirtPileConfig.Color
	cube.Material = DirtPileConfig.Material
	cube.Parent = viewport

	local camera = Instance.new("Camera")
	camera.FieldOfView = settings.FieldOfView
	camera.CFrame = CFrame.lookAt(settings.CameraDirection * settings.CameraDistance, Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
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
	label.Font = Enum.Font.GothamBold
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
		gain.Position = UDim2.new(1, -HudRowConfig.TextWidth, 0, -CONFIG.GainRise * fade)
		gain.TextTransparency = fade
		gain.TextStrokeTransparency = math.max(fade, CONFIG.TextStrokeTransparency)
		gain.Visible = fade < 1
	end)
end

function DirtCounterHud.new(playerGui: Instance): DirtCounterHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "DirtCounter"
	screen.ResetOnSpawn = false
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local container = createContainer(screen)

	createIcon(container)

	local self = setmetatable({
		_screen = screen,
		_container = container,
		_number = createText("Number", container),
		_gain = createGain(container),
		_pulse = SpringModule.new(1, CONFIG.PulseSpring),
		_flash = SpringModule.new(CONFIG.TextColor, CONFIG.FlashSpring),
		_rise = SpringModule.new(1, CONFIG.GainSpring),
	}, DirtCounterHud)
	bindSprings(self)

	return self
end

-- Encostada na margem esquerda, a partir da base da tela
function DirtCounterHud.setBottomOffset(self: DirtCounterHud, bottomOffset: number)
	self._container.Position = UDim2.new(0, CONFIG.LeftMargin, 1, -bottomOffset)
end

-- A área segura, a mesma em que os outros elementos do HUD se posicionam
function DirtCounterHud.getScreenSize(self: DirtCounterHud): Vector2
	return self._screen.AbsoluteSize
end

-- A conexão acaba junto com a tela, no Destroy
function DirtCounterHud.onScreenSizeChanged(self: DirtCounterHud, callback: () -> ())
	self._screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback)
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

function DirtCounterHud.setVisible(self: DirtCounterHud, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function DirtCounterHud.Destroy(self: DirtCounterHud)
	self._pulse:Destroy()
	self._flash:Destroy()
	self._rise:Destroy()
	self._screen:Destroy()
end

return DirtCounterHud
