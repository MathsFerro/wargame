--!strict
-- Explosão em blocos: clarão, fumaça e pedacinhos, reaproveitados por pool. O gráfico "Low"
-- deixa só o clarão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectGroup = require(script.Parent.Parent.ShotEffects.EffectGroup)
local EffectPart = require(script.Parent.Parent.ShotEffects.EffectPart)
local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)

local EFFECT = ThrowableConfig.Effect

local random = Random.new()

-- progress vai de 0 a 1
type Motion = (direction: Vector3, progress: number) -> (Vector3, number)

local function createGroup(
	count: number,
	color: Color3,
	material: Enum.Material
): EffectGroup.EffectGroup
	return EffectGroup.new({
		Create = function(): { Part }
			local pieces = {}
			for _ = 1, count do
				local part = EffectPart.create()
				part.Color = color
				part.Material = material
				table.insert(pieces, part)
			end
			return pieces
		end,
		-- A animação define a transparência já no primeiro quadro
		Show = function(_: { Part }) end,
		Hide = function(pieces: { Part })
			for _, part in pieces do
				EffectPart.hide(part)
			end
		end,
		MaxActive = EFFECT.MaxActive,
	})
end

local flashGroup = createGroup(EFFECT.Flash.Count, EFFECT.Flash.Color, Enum.Material.Neon)
local smokeGroup = createGroup(EFFECT.Smoke.Count, EFFECT.Smoke.Color, Enum.Material.SmoothPlastic)
local debrisGroup =
	createGroup(EFFECT.Debris.Count, EFFECT.Debris.Color, Enum.Material.SmoothPlastic)

-- Cada peça com a própria direção e giro, sorteados uma vez
local function play(
	group: EffectGroup.EffectGroup,
	count: number,
	duration: number,
	position: Vector3,
	motion: Motion
)
	local directions, rotations = {}, {}
	for index = 1, count do
		directions[index] = random:NextUnitVector()
		rotations[index] = CFrame.Angles(
			random:NextNumber(0, math.pi),
			random:NextNumber(0, math.pi),
			random:NextNumber(0, math.pi)
		)
	end

	group:play(duration, function(pieces: { Part }, progress: number)
		for index, part in pieces do
			local offset, size = motion(directions[index], progress)
			part.Size = Vector3.one * size
			part.CFrame = CFrame.new(position + offset) * rotations[index]
			part.Transparency = progress
		end
	end)
end

local function playFlash(position: Vector3)
	local flash = EFFECT.Flash
	play(flashGroup, flash.Count, flash.Duration, position, function(direction, progress)
		return direction * flash.Size / 4 * progress, flash.Size * (0.3 + 0.7 * progress)
	end)
end

local function playSmoke(position: Vector3)
	local smoke = EFFECT.Smoke
	play(smokeGroup, smoke.Count, smoke.Duration, position, function(direction, progress)
		local offset = direction * smoke.Spread * progress + Vector3.yAxis * smoke.Rise * progress

		return offset, smoke.Size * (0.5 + 0.5 * progress)
	end)
end

local function playDebris(position: Vector3)
	local debris = EFFECT.Debris
	play(debrisGroup, debris.Count, debris.Duration, position, function(direction, progress)
		local elapsed = progress * debris.Duration
		-- Só para cima e para os lados, para não entrarem no chão
		local velocity = Vector3.new(direction.X, math.abs(direction.Y), direction.Z) * debris.Speed
		local drop = Vector3.yAxis * debris.Gravity * elapsed ^ 2 / 2

		return velocity * elapsed - drop, debris.Size
	end)
end

local ExplosionEffect = {}

function ExplosionEffect.play(position: Vector3)
	if not EffectPart.isInRange(position, position, EFFECT.MaxDistance) then
		return
	end

	playFlash(position)
	if not GraphicsQuality.isLow() then
		playSmoke(position)
		playDebris(position)
	end
end

return table.freeze(ExplosionEffect)
