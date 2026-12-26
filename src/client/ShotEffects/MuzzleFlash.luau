--!strict
-- Clarão na boca da arma: duas pontas retas em X. Acompanha a arma enquanto dura.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectGroup = require(script.Parent.EffectGroup)
local EffectPart = require(script.Parent.EffectPart)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)

local settings = ShotEffectConfig.MuzzleFlash

local random = Random.new()

-- O X repete a cada quarto de volta: sortear mais que isso não muda o desenho
local MAX_ROLL = math.pi / 2

-- Giro de cada ponta no plano da tela
local SPIKE_ROTATIONS = table.freeze({
	CFrame.Angles(0, 0, math.rad(45)),
	CFrame.Angles(0, 0, math.rad(-45)),
})

local function createSpikes(): { Part }
	local spikes = {}
	for _ = 1, #SPIKE_ROTATIONS do
		local part = EffectPart.create()
		part.Material = Enum.Material.Neon
		part.Color = settings.Color
		table.insert(spikes, part)
	end

	return spikes
end

local function showSpikes(spikes: { Part })
	for _, part in spikes do
		part.Transparency = settings.Transparency
	end
end

local function hideSpikes(spikes: { Part })
	for _, part in spikes do
		EffectPart.hide(part)
	end
end

local group = EffectGroup.new({
	Create = createSpikes,
	Show = showSpikes,
	Hide = hideSpikes,
	MaxActive = settings.MaxActive,
})

local MuzzleFlash = {}

-- findMuzzle retorna nil se a arma sumir; o clarão fica onde estava até acabar
function MuzzleFlash.play(findMuzzle: () -> Vector3?, scale: number)
	local position = findMuzzle()
	if not position or not EffectPart.isInRange(position, position, settings.MaxDistance) then
		return
	end

	local size = Vector3.new(settings.Size, settings.Thickness, settings.Thickness) * scale

	-- Sorteado uma vez por tiro, para cada clarão sair diferente sem girar enquanto dura
	local roll = CFrame.Angles(0, 0, random:NextNumber(0, MAX_ROLL))

	local spikes: { Part } = group:play(settings.Duration, function(parts: { Part })
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end

		local facing = camera.CFrame.Rotation * roll + (findMuzzle() or position)
		for index, part in parts do
			part.CFrame = facing * SPIKE_ROTATIONS[index]
		end
	end)
	for _, part in spikes do
		part.Size = size
	end
end

return table.freeze(MuzzleFlash)
