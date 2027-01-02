--!strict
-- Um número de dano sobre um alvo. Fica preso a um ponto próprio, e não ao corpo, que some na
-- morte e é destruído depois. Como flutua acima do alvo, só o AlwaysOnTop desligado não basta:
-- ele também some quando a câmera não enxerga a cabeça nem o corpo do inimigo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local LineOfSight = require(script.Parent.LineOfSight)
local ShieldBadge = require(script.Parent.ShieldBadge)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)

local COLORS = CombatFeedbackConfig.HitColors
local CONFIG = CombatFeedbackConfig.DamageNumber

local REST_POSITION = UDim2.new(0.5, 0, 0.5, -CONFIG.PixelLift)

type State = {
	_anchor: Attachment,
	_billboard: BillboardGui,
	_label: TextLabel,
	_outline: UIStroke,
	_pop: SpringModule.Spring<number>,
	_target: Model?,
	_badge: ShieldBadge.ShieldBadge?, -- criado no primeiro acerto em um escudo
	_color: Color3, -- a do último acerto, sem contar o azul do escudo
	_isShielded: boolean,
	-- Onde o alvo estava da última vez em que foi visto vivo
	_headPoint: Vector3,
	_bodyPoint: Vector3,
	_nextSightCheck: number, -- em os.clock()
	_total: number,
	_fallsAt: number, -- em os.clock()
	_isHolding: boolean, -- o alvo morreu: parado no lugar da morte
}

local DamageNumber = {}
DamageNumber.__index = DamageNumber

export type DamageNumber = typeof(setmetatable({} :: State, DamageNumber))

local function createLabel(billboard: BillboardGui): (TextLabel, UIStroke, UIScale)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = UDim2.fromOffset(CONFIG.BillboardSize.X, CONFIG.HeadshotTextSize)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.TitleFont
	label.Parent = billboard

	local outline = Instance.new("UIStroke")
	outline.Color = COLORS.Outline
	outline.Thickness = CONFIG.OutlineThickness
	outline.Parent = label

	local scale = Instance.new("UIScale")
	scale.Parent = label

	return label, outline, scale
end

-- parent precisa estar no PlayerGui
function DamageNumber.new(parent: Instance): DamageNumber
	local anchor = Instance.new("Attachment")
	anchor.Name = "DamageNumber"
	anchor.Parent = workspace.Terrain

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "DamageNumber"
	billboard.Adornee = anchor
	billboard.Size = UDim2.fromOffset(CONFIG.BillboardSize.X, CONFIG.BillboardSize.Y)
	billboard.LightInfluence = 0
	billboard.ResetOnSpawn = false
	billboard.Enabled = false
	billboard.Parent = parent

	local label, outline, scale = createLabel(billboard)

	-- 1 no instante de cada acerto, 0 assentado
	local pop = SpringModule.new(0, CONFIG.PopSpring)
	pop:Bind(function(value)
		scale.Scale = 1 + (CONFIG.PopScale - 1) * value
	end)

	return setmetatable({
		_anchor = anchor,
		_billboard = billboard,
		_label = label,
		_outline = outline,
		_pop = pop,
		_color = COLORS.Body,
		_isShielded = false,
		_headPoint = Vector3.zero,
		_bodyPoint = Vector3.zero,
		_nextSightCheck = 0,
		_total = 0,
		_fallsAt = 0,
		_isHolding = false,
	}, DamageNumber)
end

local function findPartPosition(target: Model?, partName: string): Vector3?
	local part = target and target:FindFirstChild(partName)

	return if part and part:IsA("BasePart") then part.Position else nil
end

local function isTargetAlive(target: Model?): boolean
	if not target or not target.Parent then
		return false
	end

	local humanoid = target:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
end

-- Sem a peça neste client, fica o último ponto conhecido
local function follow(self: DamageNumber)
	self._headPoint = findPartPosition(self._target, "Head") or self._headPoint
	self._bodyPoint = findPartPosition(self._target, "HumanoidRootPart") or self._bodyPoint
	self._anchor.WorldPosition = self._headPoint + Vector3.yAxis * CONFIG.HeightAboveHead
end

local function refreshVisibility(self: DamageNumber, now: number)
	if now < self._nextSightCheck then
		return
	end

	self._nextSightCheck = now + CONFIG.VisibilityInterval
	self._billboard.Enabled = LineOfSight.isVisible(self._headPoint)
		or LineOfSight.isVisible(self._bodyPoint)
end

local function setFade(self: DamageNumber, transparency: number)
	self._label.TextTransparency = transparency
	self._outline.Transparency = transparency
	if self._badge then
		self._badge:setFade(transparency)
	end
end

local function setShielded(self: DamageNumber, isShielded: boolean)
	self._isShielded = isShielded
	self._label.TextColor3 = if isShielded then COLORS.Shield else self._color
end

local function getBadge(self: DamageNumber): ShieldBadge.ShieldBadge
	local badge = self._badge or ShieldBadge.new(self._label)
	self._badge = badge

	return badge
end

local function showShield(self: DamageNumber, hit: WeaponServiceClient.Hit)
	setShielded(self, hit.IsShielded)
	if hit.HasBrokenShield then
		getBadge(self):shatter(os.clock())
	elseif hit.IsShielded then
		getBadge(self):pulse()
	elseif self._badge then
		self._badge:dismiss()
	end
end

-- O escudo pode acabar sem um acerto próprio, quebrado por outro jogador
local function refreshShield(self: DamageNumber)
	local target = self._target
	if not self._isShielded or not target or ShieldModule.read(target) > 0 then
		return
	end

	setShielded(self, false)
	if self._badge then
		self._badge:hide()
	end
end

local function hold(self: DamageNumber, now: number)
	if not self._isHolding then
		self._isHolding = true
		self._fallsAt = now + CONFIG.DeathHoldDuration
	end
end

-- Prepara um número saído do pool. position serve se o alvo não chegou a este client
function DamageNumber.start(self: DamageNumber, target: Model?, position: Vector3)
	self._target = target
	self._total = 0
	self._isHolding = false
	self._label.Position = REST_POSITION
	self._label.Rotation = 0
	self._isShielded = false
	if self._badge then
		self._badge:hide()
	end
	setFade(self, 0)
	self._headPoint = position
	self._bodyPoint = position
	follow(self)
	self._nextSightCheck = 0
	refreshVisibility(self, os.clock())
end

function DamageNumber.add(self: DamageNumber, hit: WeaponServiceClient.Hit)
	local now = os.clock()
	self._total += hit.Damage
	self._label.Text = tostring(math.round(self._total))
	self._color = if hit.IsElimination
		then COLORS.Elimination
		elseif hit.IsHeadshot then COLORS.Headshot
		else COLORS.Body
	showShield(self, hit)
	self._label.TextSize = if hit.IsHeadshot then CONFIG.HeadshotTextSize else CONFIG.TextSize
	self._pop:SetPosition(1)
	self._pop:SetTarget(0)

	if hit.IsElimination then
		hold(self, now)
	elseif not self._isHolding then
		self._fallsAt = now + CONFIG.IdleDuration
	end
end

function DamageNumber.isFalling(self: DamageNumber, now: number): boolean
	return now >= self._fallsAt
end

local function animateFall(self: DamageNumber, progress: number)
	-- Acelera, como uma queda
	local eased = progress * progress
	self._label.Position = REST_POSITION
		+ UDim2.fromOffset(CONFIG.FallDrift * progress, CONFIG.FallDistance * eased)
	self._label.Rotation = CONFIG.FallRotation * eased
	setFade(self, eased)
end

-- Retorna true quando o número terminou de cair
function DamageNumber.update(self: DamageNumber, now: number): boolean
	refreshVisibility(self, now)
	refreshShield(self)
	if self._badge then
		self._badge:update(now)
	end

	if self:isFalling(now) then
		local progress = (now - self._fallsAt) / CONFIG.FallDuration
		animateFall(self, math.min(progress, 1))
		return progress >= 1
	end

	if self._isHolding then
		return false
	end

	-- Inclui a morte causada por outro jogador
	if not isTargetAlive(self._target) then
		hold(self, now)
		return false
	end

	follow(self)

	return false
end

function DamageNumber.hide(self: DamageNumber)
	self._target = nil
	self._billboard.Enabled = false
end

function DamageNumber.Destroy(self: DamageNumber)
	self._pop:Destroy()
	if self._badge then
		self._badge:Destroy()
	end
	self._billboard:Destroy()
	self._anchor:Destroy()
end

return DamageNumber
