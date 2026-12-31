--!strict
-- Vida do jogador: a barra e, acima dela, o escudo em segmentos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockBar = require(script.Parent.Parent.Hud.BlockBar)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local HealthHudLayout = require(script.Parent.HealthHudLayout)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local CONFIG = HealthConfig.Hud
local SHIELD = HealthConfig.Shield

type State = {
	_screen: ScreenGui,
	_shieldSegments: { BlockBar.BlockBar },
	_shieldPulse: SpringModule.Spring<number>,
	_bar: BlockBar.BlockBar,
	_place: () -> (),
	_connections: { RBXScriptConnection },
}

local HealthHud = {}
HealthHud.__index = HealthHud

export type HealthHud = typeof(setmetatable({} :: State, HealthHud))

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.AnchorPoint = Vector2.new(0, 1)
	container.Size = UDim2.fromOffset(HealthHudLayout.WIDTH, HealthHudLayout.HEIGHT)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

local function createShieldBar(parent: Instance): { BlockBar.BlockBar }
	local segments = {}
	local count = SHIELD.Segments
	local gap = UiConfig.HudBox.Gap
	local width = (CONFIG.BarWidth - gap * (count - 1)) / count

	for index = 1, count do
		local segment = BlockBar.new(
			parent,
			UDim2.fromOffset((index - 1) * (width + gap), 0),
			Vector2.new(width, CONFIG.ShieldBarHeight),
			CONFIG.BarPadding,
			SHIELD.Color
		)
		table.insert(segments, segment)
	end

	return segments
end

-- A linha dos segmentos, ancorada no centro para o pulso crescer por igual
local function createShieldRow(parent: Instance): (Frame, SpringModule.Spring<number>)
	local row = Instance.new("Frame")
	row.Name = "Shield"
	row.AnchorPoint = Vector2.one / 2
	row.Position = UDim2.fromOffset(CONFIG.BarWidth / 2, CONFIG.ShieldBarHeight / 2)
	row.Size = UDim2.fromOffset(CONFIG.BarWidth, CONFIG.ShieldBarHeight)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local scale = Instance.new("UIScale")
	scale.Parent = row

	-- 1 no instante do ganho, 0 assentado
	local pulse = SpringModule.new(0, CONFIG.ShieldGain.Spring)
	pulse:Bind(function(value)
		scale.Scale = 1 + (CONFIG.ShieldGain.Scale - 1) * value
	end)

	return row, pulse
end

local function createHealthBar(parent: Instance): BlockBar.BlockBar
	return BlockBar.new(
		parent,
		UDim2.fromOffset(0, CONFIG.ShieldBarHeight + CONFIG.BarGap),
		Vector2.new(CONFIG.BarWidth, CONFIG.HealthBarHeight),
		CONFIG.BarPadding,
		CONFIG.HealthColor
	)
end

local function watchPlacement(
	screen: ScreenGui,
	container: Frame
): (() -> (), { RBXScriptConnection })
	local isTouch = false

	local function place()
		local bottomOffset = HealthHudLayout.computeBottomOffset(isTouch, screen.AbsoluteSize)
		container.Position = UDim2.new(0, CONFIG.LeftMargin, 1, -bottomOffset)
	end

	local connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place),
		-- A altura depende também do fator, e a ordem entre os dois avisos não é garantida
		ScreenScaleModule.observe(place),
		TouchInput.observe(function(value: boolean)
			isTouch = value
			place()
		end),
	}

	return place, connections
end

function HealthHud.new(playerGui: Instance): HealthHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Health"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local container = createContainer(ScreenScaleModule.createRoot(screen))
	local shieldRow, shieldPulse = createShieldRow(container)
	local shieldSegments = createShieldBar(shieldRow)
	local bar = createHealthBar(container)
	local place, connections = watchPlacement(screen, container)

	return setmetatable({
		_screen = screen,
		_shieldSegments = shieldSegments,
		_shieldPulse = shieldPulse,
		_bar = bar,
		_place = place,
		_connections = connections,
	}, HealthHud)
end

function HealthHud.setHealth(self: HealthHud, health: number, maxHealth: number)
	local fraction = if maxHealth > 0 then math.clamp(health / maxHealth, 0, 1) else 0

	local isLow = fraction <= CONFIG.LowFraction

	self._bar:setFraction(fraction)
	self._bar:setColor(if isLow then CONFIG.LowHealthColor else CONFIG.HealthColor)
end

-- Os segmentos enchem um de cada vez, da esquerda para a direita
function HealthHud.setShield(self: HealthHud, points: number)
	local filled = points / SHIELD.MaxPoints * #self._shieldSegments
	for index, segment in self._shieldSegments do
		segment:setFraction(filled - (index - 1))
	end
end

-- Só o movimento: o quanto está cheio vem do setShield
function HealthHud.playShieldGain(self: HealthHud)
	self._shieldPulse:SetPosition(1)
	self._shieldPulse:SetTarget(0)
end

function HealthHud.setVisible(self: HealthHud, isVisible: boolean)
	self._screen.Enabled = isVisible
	-- A tela desligada pode não ter avisado a última mudança de tamanho
	if isVisible then
		self._place()
	end
end

function HealthHud.Destroy(self: HealthHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._shieldPulse:Destroy()
	self._screen:Destroy()
end

return HealthHud
