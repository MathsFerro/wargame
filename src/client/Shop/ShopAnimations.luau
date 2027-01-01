--!strict
-- Animações da loja: entrada dos blocos, reação ao toque e, fora do gráfico Low, o brilho e o
-- pulso nos destaques e nos selos, o contorno do VIP pulsando e os ícones flutuando. Parada, nada
-- roda. Anima qualquer conjunto de cards da loja, como os do menu de compra da tela de morte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EntranceModule = require(ReplicatedStorage.Shared.Modules.EntranceModule)
local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = ShopConfig.Animation

local SHINE_START = Vector2.new(-1, 0)
local SHINE_END = Vector2.new(1, 0)

type BlockMotion = {
	block: ShopContent.Block,
	applyEntrance: EntranceModule.Apply,
	press: SpringModule.Spring<number>, -- escala do toque, em repouso em 1
}

type State = {
	_animated: ShopContent.Animated,
	_motions: { BlockMotion },
	_shines: { Tween },
	_glow: Tween?, -- só com um contorno que pulsa
	_pulses: { Tween },
	_floats: { Tween },
	_iconPositions: { UDim2 },
	_stopEntrance: (() -> ())?,
	_connections: { RBXScriptConnection },
	_isRunning: boolean,
}

local ShopAnimations = {}
ShopAnimations.__index = ShopAnimations

export type ShopAnimations = typeof(setmetatable({} :: State, ShopAnimations))

local function createMotion(block: ShopContent.Block): BlockMotion
	local press = SpringModule.new(1, config.PressSpring)
	local progress = 1

	-- Quanto a base sobe ao encolher: descer o mesmo tanto a deixa parada
	local startOffset = block.height * (1 - ui.Entrance.Scale) / 2

	local function apply()
		block.body.Position = UDim2.new(0.5, 0, 0.5, (1 - progress) * startOffset)
		block.scale.Scale = EntranceModule.getScale(progress) * press:GetPosition()
	end
	press:Bind(apply)

	local function applyEntrance(entranceProgress: number, isShown: boolean)
		progress = entranceProgress
		block.body.Visible = isShown
		apply()
	end

	return { block = block, applyEntrance = applyEntrance, press = press }
end

-- Ida e volta sem fim
local function createLoop(target: Instance, duration: number, goal: { [string]: any }): Tween
	local info =
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

	return TweenService:Create(target, info, goal)
end

local function createShine(gradient: UIGradient): Tween
	local info = TweenInfo.new(
		config.ShineDuration,
		Enum.EasingStyle.Linear,
		Enum.EasingDirection.Out,
		-1,
		false,
		config.ShineInterval
	)

	return TweenService:Create(gradient, info, { Offset = SHINE_END })
end

local function stopDecorations(self: ShopAnimations)
	for index, shine in self._animated.shines do
		self._shines[index]:Cancel()
		shine.frame.Visible = false
	end
	local glowBorder = self._animated.glowBorder
	if self._glow and glowBorder then
		self._glow:Cancel()
		glowBorder.Color = VipConfig.GoldColor
	end
	for index, badge in self._animated.badges do
		self._pulses[index]:Cancel()
		badge.scale.Scale = 1
	end
	for index, icon in self._animated.icons do
		self._floats[index]:Cancel()
		icon.Position = self._iconPositions[index]
	end
end

local function playDecorations(self: ShopAnimations)
	stopDecorations(self)
	if GraphicsQuality.isLow() then
		return
	end

	for index, shine in self._animated.shines do
		shine.gradient.Offset = SHINE_START
		shine.frame.Visible = true
		self._shines[index]:Play()
	end
	if self._glow then
		self._glow:Play()
	end
	for _, pulse in self._pulses do
		pulse:Play()
	end

	-- Parte de baixo do lugar e sobe até o mesmo tanto acima dele
	local offset = UDim2.fromOffset(0, config.FloatDistance)
	for index, icon in self._animated.icons do
		icon.Position = self._iconPositions[index] + offset
		self._floats[index]:Play()
	end
end

local function createFloats(icons: { GuiObject }): ({ Tween }, { UDim2 })
	local floats: { Tween } = {}
	local positions: { UDim2 } = {}
	for index, icon in icons do
		positions[index] = icon.Position
		local goal = icon.Position - UDim2.fromOffset(0, config.FloatDistance)
		floats[index] = createLoop(icon, config.FloatDuration, { Position = goal })
	end

	return floats, positions
end

local function createShines(shines: { ShopContent.Shine }): { Tween }
	local tweens: { Tween } = {}
	for index, shine in shines do
		tweens[index] = createShine(shine.gradient)
	end

	return tweens
end

local function createPulses(badges: { ShopContent.Badge }): { Tween }
	local goal = { Scale = config.BadgePulseScale }
	local tweens: { Tween } = {}
	for index, badge in badges do
		tweens[index] = createLoop(badge.scale, config.BadgePulseDuration, goal)
	end

	return tweens
end

local function createGlow(border: UIStroke): Tween
	return createLoop(border, config.GlowDuration, { Color = ShopConfig.VipGlowColor })
end

function ShopAnimations.new(animated: ShopContent.Animated): ShopAnimations
	local motions: { BlockMotion } = {}
	local connections: { RBXScriptConnection } = {}
	for _, block in animated.blocks do
		local motion = createMotion(block)
		table.insert(motions, motion)
		if block.hitbox then
			table.insert(
				connections,
				block.hitbox.Activated:Connect(function()
					motion.press:Impulse(-config.PressImpulse)
				end)
			)
		end
	end

	local floats, iconPositions = createFloats(animated.icons)

	return setmetatable({
		_animated = animated,
		_motions = motions,
		_shines = createShines(animated.shines),
		_glow = if animated.glowBorder then createGlow(animated.glowBorder) else nil,
		_pulses = createPulses(animated.badges),
		_floats = floats,
		_iconPositions = iconPositions,
		_stopEntrance = nil :: (() -> ())?,
		_connections = connections,
		_isRunning = false,
	}, ShopAnimations)
end

-- Para tudo e deixa cada peça no lugar
function ShopAnimations.stop(self: ShopAnimations)
	self._isRunning = false
	if self._stopEntrance then
		self._stopEntrance()
		self._stopEntrance = nil
	end

	for _, motion in self._motions do
		motion.press:SetTarget(1)
		motion.press:SetPosition(1)
	end

	stopDecorations(self)
end

-- Começa do zero, inclusive a entrada
function ShopAnimations.play(self: ShopAnimations)
	self:stop()
	self._isRunning = true

	local appliers: { EntranceModule.Apply } = {}
	for index, motion in self._motions do
		appliers[index] = motion.applyEntrance
	end
	self._stopEntrance = EntranceModule.play(appliers)

	playDecorations(self)
end

-- O gráfico mudou: liga ou desliga os enfeites sem repetir a entrada
function ShopAnimations.refreshQuality(self: ShopAnimations)
	if self._isRunning then
		playDecorations(self)
	end
end

function ShopAnimations.Destroy(self: ShopAnimations)
	self:stop()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	for _, motion in self._motions do
		motion.press:Destroy()
	end
end

return ShopAnimations
