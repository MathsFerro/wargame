--!strict
-- As peças dos efeitos: sem colisão, toque, sombra nem consulta de raio. Ficam fora do
-- ViewModel, que é destruído a cada troca de item. Paradas, continuam no workspace, só
-- invisíveis, para não trocar o Parent a cada tiro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SegmentModule = require(ReplicatedStorage.Shared.Modules.SegmentModule)

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "ShotEffects"
effectsFolder.Parent = workspace

local EffectPart = {}

function EffectPart.create(): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = effectsFolder

	return part
end

function EffectPart.hide(part: Part)
	part.Transparency = 1
end

-- Efeitos longe da câmera nem começam. Mede até o trecho mais próximo entre from e to; em um
-- efeito parado, os dois são o mesmo ponto
function EffectPart.isInRange(from: Vector3, to: Vector3, range: number): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and SegmentModule.distanceTo(camera.CFrame.Position, from, to) <= range
end

return table.freeze(EffectPart)
