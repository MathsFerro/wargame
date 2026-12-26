--!strict
-- Poeira ou faísca onde a bala bate: poucos pedacinhos que saem pela normal e somem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectGroup = require(script.Parent.EffectGroup)
local EffectPart = require(script.Parent.EffectPart)
local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)

local settings = ShotEffectConfig.Impact
local random = Random.new()

local function createPieces(): { Part }
	local pieces = {}
	for _ = 1, settings.PieceCount do
		table.insert(pieces, EffectPart.create())
	end

	return pieces
end

local function showPieces(pieces: { Part })
	for _, part in pieces do
		part.Transparency = 0
	end
end

local function hidePieces(pieces: { Part })
	for _, part in pieces do
		EffectPart.hide(part)
	end
end

local group = EffectGroup.new({
	Create = createPieces,
	Show = showPieces,
	Hide = hidePieces,
	MaxActive = settings.MaxActive,
})

local function createVelocities(normal: Vector3, speed: number): { Vector3 }
	local velocities = {}
	for _ = 1, settings.PieceCount do
		table.insert(velocities, (normal + random:NextUnitVector() * settings.Spread) * speed)
	end

	return velocities
end

local Impact = {}

function Impact.play(position: Vector3, normal: Vector3, style: ShotEffectConfig.ImpactStyle)
	if GraphicsQuality.isLow() then
		return
	end

	if not EffectPart.isInRange(position, position, settings.MaxDistance) then
		return
	end

	local velocities = createVelocities(normal, style.Speed)
	-- Nasce encostado na superfície, sem afundar nela
	local start = position + normal * style.PieceSize / 2

	local function animate(pieces: { Part }, progress: number)
		local elapsed = progress * settings.Duration
		local drop = Vector3.yAxis * settings.Gravity * elapsed ^ 2 / 2

		for index, part in pieces do
			part.Size = Vector3.one * style.PieceSize * (1 - progress / 2)
			part.Transparency = progress
			part.CFrame = CFrame.new(start + velocities[index] * elapsed - drop)
		end
	end

	local pieces: { Part } = group:play(settings.Duration, animate)
	for _, part in pieces do
		part.Color = style.Color
		part.Material = style.Material
	end
end

return table.freeze(Impact)
