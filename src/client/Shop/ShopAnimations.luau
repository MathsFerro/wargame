--!strict
-- Animações da loja: entrada dos blocos, reação ao toque, "x2" pulsando e, fora do gráfico Low, o
-- brilho no destaque e os ícones flutuando. Parada, nada roda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local config = ShopConfig.Animation

local SHINE_START = Vector2.new(-1, 0)
local SHINE_END = Vector2.new(1, 0)

type BlockMotion = {
	block: ShopContent.Block,
	entrance: SpringModule.Spring<number>, -- 0 fora do lugar, 1 no lugar
	press: SpringModule.Spring<number>, -- escala do toque, em repouso em 1
}

type State = {
	_content: ShopContent.Content,
	_motions: { BlockMotion },
	_highlightScale: UIScale,
	_pulse: Tween,
	_shine: Tween,
	_floats: { Tween },
	_iconPositions: { UDim2 },
	_entranceThreads: { thread },
	_connections: { RBXScriptConnection },
	_isRunning: boolean,
}

local ShopAnimations = {}
ShopAnimations.__index = ShopAnimations

export type ShopAnimations = typeof(setmetatable({} :: State, ShopAnimations))

local function createMotion(block: ShopContent.Block): BlockMotion
	local entrance = SpringModule.new(1, config.EntranceSpring)
	local press = SpringModule.new(1, config.PressSpring)

	-- Quanto a base sobe ao encolher: descer o mesmo tanto a deixa parada
	local startOffset = block.height * (1 - config.EntranceScale) / 2

	local function apply()
		local progress = entrance:GetPosition()
		local entranceScale = config.EntranceScale + (1 - config.EntranceScale) * progress
		block.body.Position = UDim2.new(0.5, 0, 0.5, (1 - progress) * startOffset)
		block.scale.Scale = entranceScale * press:GetPosition()
	end
	entrance:Bind(apply)
	press:Bind(apply)

	return { block = block, entrance = entrance, press = press }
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
	self._shine:Cancel()
	self._content.shine.Visible = false
	for index, icon in self._content.icons do
		self._floats[index]:Cancel()
		icon.Position = self._iconPositions[index]
	end
end

local function playDecorations(self: ShopAnimations)
	stopDecorations(self)
	if GraphicsQuality.isLow() then
		return
	end

	self._content.shineGradient.Offset = SHINE_START
	self._content.shine.Visible = true
	self._shine:Play()

	-- Parte de baixo do lugar e sobe até o mesmo tanto acima dele
	local offset = UDim2.fromOffset(0, config.FloatDistance)
	for index, icon in self._content.icons do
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

function ShopAnimations.new(content: ShopContent.Content): ShopAnimations
	local motions: { BlockMotion } = {}
	local connections: { RBXScriptConnection } = {}
	for _, block in content.blocks do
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

	local highlightScale = Instance.new("UIScale")
	highlightScale.Parent = content.highlight
	local floats, iconPositions = createFloats(content.icons)

	return setmetatable({
		_content = content,
		_motions = motions,
		_highlightScale = highlightScale,
		_pulse = createLoop(
			highlightScale,
			config.HighlightPulseDuration,
			{ Scale = config.HighlightPulseScale }
		),
		_shine = createShine(content.shineGradient),
		_floats = floats,
		_iconPositions = iconPositions,
		_entranceThreads = {} :: { thread },
		_connections = connections,
		_isRunning = false,
	}, ShopAnimations)
end

-- Para tudo e deixa cada peça no lugar
function ShopAnimations.stop(self: ShopAnimations)
	self._isRunning = false
	for _, thread in self._entranceThreads do
		task.cancel(thread)
	end
	table.clear(self._entranceThreads)

	for _, motion in self._motions do
		for _, spring in { motion.entrance, motion.press } do
			spring:SetTarget(1)
			spring:SetPosition(1)
		end
		motion.block.body.Visible = true
	end

	self._pulse:Cancel()
	self._highlightScale.Scale = 1
	stopDecorations(self)
end

-- Começa do zero, inclusive a entrada
function ShopAnimations.play(self: ShopAnimations)
	self:stop()
	self._isRunning = true

	for index, motion in self._motions do
		motion.block.body.Visible = false
		motion.entrance:SetTarget(0)
		motion.entrance:SetPosition(0)
		local thread = task.delay((index - 1) * config.EntranceInterval, function()
			motion.block.body.Visible = true
			motion.entrance:SetTarget(1)
		end)
		table.insert(self._entranceThreads, thread)
	end

	self._pulse:Play()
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
		motion.entrance:Destroy()
		motion.press:Destroy()
	end
end

return ShopAnimations
