--!strict
-- A câmera enxerga um ponto? Só o cenário e a fumaça tampam: personagens, o que está preso à
-- câmera (a arma na tela) e peças invisíveis são atravessados.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

-- Peças atravessadas antes de desistir e considerar o ponto tampado
local MAX_PASSES = 8

local player = Players.LocalPlayer

-- Reaproveitado em toda consulta
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local function findCharacter(part: Instance): Model?
	local model = part:FindFirstAncestorOfClass("Model")
	while model and not model:FindFirstChildOfClass("Humanoid") do
		model = model:FindFirstAncestorOfClass("Model")
	end

	return model
end

-- nil se a peça tampa a visão; senão, o que deixar de fora na próxima tentativa
local function findSeeThrough(part: BasePart): Instance?
	local character = findCharacter(part)
	if character then
		return character
	end

	-- A transparência do Terrain não diz se ele aparece
	if part.Transparency >= 1 and not part:IsA("Terrain") then
		return part
	end

	return nil
end

local LineOfSight = {}

function LineOfSight.isVisible(point: Vector3): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end

	local origin = camera.CFrame.Position
	-- As bolas ficam fora dos raios, então a fumaça é conferida pela geometria
	if SmokeVolumeModule.isSegmentBlocked(origin, point) then
		return false
	end

	local ownCharacter: Instance = player.Character or camera
	raycastParams.FilterDescendantsInstances = { camera, ownCharacter }

	for _ = 1, MAX_PASSES do
		local result = workspace:Raycast(origin, point - origin, raycastParams)
		if not result then
			return true
		end

		local seeThrough = findSeeThrough(result.Instance)
		if not seeThrough then
			return false
		end
		raycastParams:AddToFilter(seeThrough)
	end

	return false
end

return table.freeze(LineOfSight)
