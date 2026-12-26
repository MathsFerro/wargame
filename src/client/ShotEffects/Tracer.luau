--!strict
-- Rastro curto que viaja da boca da arma até onde a bala parou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectGroup = require(script.Parent.EffectGroup)
local EffectPart = require(script.Parent.EffectPart)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)

local settings = ShotEffectConfig.Tracer

local function createTracer(): Part
	local part = EffectPart.create()
	part.Material = Enum.Material.Neon

	return part
end

local function showTracer(part: Part)
	part.Transparency = settings.Transparency
end

local group = EffectGroup.new({
	Create = createTracer,
	Show = showTracer,
	Hide = EffectPart.hide,
	MaxActive = settings.MaxActive,
})

local Tracer = {}

function Tracer.play(from: Vector3, to: Vector3, color: Color3)
	local distance = (to - from).Magnitude
	if distance == 0 or not EffectPart.isInRange(from, to, settings.MaxDistance) then
		return
	end

	local direction = (to - from).Unit

	-- Já nasce com o comprimento cheio, senão um tiro curto não apareceria em FPS baixo
	local function animate(part: Part, progress: number)
		local tail = distance * progress
		local head = math.min(tail + settings.Length, distance)
		local middle = from + direction * (head + tail) / 2

		part.Size = Vector3.new(settings.Thickness, settings.Thickness, head - tail)
		part.CFrame = CFrame.lookAlong(middle, direction)
	end

	local tracer: Part = group:play(distance / settings.Speed, animate)
	tracer.Color = color
end

return table.freeze(Tracer)
