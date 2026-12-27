--!strict
-- O escudo sobre um número de dano: pulsa a cada acerto e, na quebra, vira um escudo rachado
-- cujas metades caem para os lados e somem rápido. Preso ao texto, acompanha a queda dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local createShieldIcon = require(script.Parent.createShieldIcon)

local CONFIG = CombatFeedbackConfig.ShieldBadge
-- Centro do ícone, acima do topo do texto
local REST_POSITION = UDim2.new(0.5, 0, 0, -CONFIG.Gap - CONFIG.Size.Y / 2)

type State = {
	_holder: Frame,
	_intact: createShieldIcon.ShieldIcon,
	_broken: createShieldIcon.ShieldIcon,
	_pulse: SpringModule.Spring<number>,
	_brokenAt: number?, -- em os.clock(); só durante a quebra
	_numberFade: number, -- transparência do número que o carrega
	_breakFade: number,
}

local ShieldBadge = {}
ShieldBadge.__index = ShieldBadge

export type ShieldBadge = typeof(setmetatable({} :: State, ShieldBadge))

function ShieldBadge.new(parent: GuiObject): ShieldBadge
	local holder = Instance.new("Frame")
	holder.Name = "ShieldBadge"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = REST_POSITION
	holder.Size = UDim2.fromOffset(CONFIG.Size.X, CONFIG.Size.Y)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local scale = Instance.new("UIScale")
	scale.Parent = holder

	-- 1 no instante de cada acerto, 0 assentado
	local pulse = SpringModule.new(0, CONFIG.PulseSpring)
	pulse:Bind(function(value)
		scale.Scale = 1 + (CONFIG.PulseScale - 1) * value
	end)

	return setmetatable({
		_holder = holder,
		_intact = createShieldIcon(holder, false),
		_broken = createShieldIcon(holder, true),
		_pulse = pulse,
		_numberFade = 0,
		_breakFade = 0,
	}, ShieldBadge)
end

local function applyFade(self: ShieldBadge)
	local transparency = math.max(self._numberFade, self._breakFade)
	for _, icon in { self._intact, self._broken } do
		for _, part in icon.Parts do
			part.BackgroundTransparency = transparency
		end
	end
end

-- progress 0 é o repouso; a esquerda vai para a esquerda e a direita para a direita
local function placeHalves(self: ShieldBadge, progress: number)
	for index, half in self._broken.Halves do
		local side = if index == 1 then -1 else 1
		local restLeft = (index - 1) * (CONFIG.Size.X // 2)
		half.Position = UDim2.fromOffset(
			restLeft + side * CONFIG.BrokenDrift * progress,
			-- Acelera, como uma queda
			CONFIG.BrokenFall * progress * progress
		)
		half.Rotation = side * CONFIG.BrokenRotation * progress
	end
end

local function showIcon(self: ShieldBadge, icon: createShieldIcon.ShieldIcon)
	self._intact.Container.Visible = icon == self._intact
	self._broken.Container.Visible = icon == self._broken
	placeHalves(self, 0)
	self._breakFade = 0
	applyFade(self)
	self._pulse:SetPosition(1)
	self._pulse:SetTarget(0)
end

-- Um acerto que o escudo segurou
function ShieldBadge.pulse(self: ShieldBadge)
	self._brokenAt = nil
	showIcon(self, self._intact)
end

-- O acerto que acabou com o escudo
function ShieldBadge.shatter(self: ShieldBadge, now: number)
	self._brokenAt = now
	showIcon(self, self._broken)
end

function ShieldBadge.hide(self: ShieldBadge)
	self._brokenAt = nil
	self._intact.Container.Visible = false
	self._broken.Container.Visible = false
	placeHalves(self, 0)
end

-- Um acerto já sem escudo: a quebra que ainda está na tela termina de sumir
function ShieldBadge.dismiss(self: ShieldBadge)
	if not self._brokenAt then
		self:hide()
	end
end

function ShieldBadge.setFade(self: ShieldBadge, transparency: number)
	if self._numberFade == transparency then
		return
	end

	self._numberFade = transparency
	applyFade(self)
end

function ShieldBadge.update(self: ShieldBadge, now: number)
	local brokenAt = self._brokenAt
	if not brokenAt then
		return
	end

	local progress = (now - brokenAt) / CONFIG.BrokenDuration
	if progress >= 1 then
		self:hide()
		return
	end

	local fadeLength = 1 - CONFIG.BrokenFadeStart
	self._breakFade = math.max(progress - CONFIG.BrokenFadeStart, 0) / fadeLength
	-- Antes disso o escudo fica inteiro no lugar, só rachado
	local splitLength = 1 - CONFIG.BrokenSplitStart
	placeHalves(self, math.max(progress - CONFIG.BrokenSplitStart, 0) / splitLength)
	applyFade(self)
end

function ShieldBadge.Destroy(self: ShieldBadge)
	self._pulse:Destroy()
	self._holder:Destroy()
end

return ShieldBadge
