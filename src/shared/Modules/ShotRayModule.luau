--!strict
-- Raio do tiro, o mesmo no server, que decide o acerto, e no client, que mira e prevê os efeitos.

local BlockHealthModule = require(script.Parent.BlockHealthModule)
local CharacterLookupModule = require(script.Parent.CharacterLookupModule)
local ConstructionModule = require(script.Parent.ConstructionModule)
local CrouchPoseModule = require(script.Parent.CrouchPoseModule)
local DirtStripModule = require(script.Parent.DirtStripModule)
local LeanPoseModule = require(script.Parent.LeanPoseModule)
local ShotEffectConfig = require(script.Parent.Parent.ShotEffectConfig)

-- Reaproveitado para não criar um objeto por disparo. Nada aqui pausa a thread.
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

export type Trace = {
	Part: BasePart?, -- nil se nada foi atingido
	EndPoint: Vector3, -- onde a bala parou, ou o fim do raio
	Normal: Vector3,
	Surface: ShotEffectConfig.Surface,
}

local ShotRayModule = {}

-- Acessórios são atravessados para um chapéu não anular o acerto na cabeça, a raiz de quem está
-- deitado ou inclinado, por ser invisível, e o arame farpado, que a bala não acerta
local function findPassThrough(part: BasePart): Instance?
	local isHiddenRoot = CrouchPoseModule.isProneRoot(part) or LeanPoseModule.isLeaningRoot(part)
	if isHiddenRoot or ConstructionModule.isPassable(part) then
		return part
	end

	return part:FindFirstAncestorWhichIsA("Accoutrement")
end

local function classifySurface(result: RaycastResult): ShotEffectConfig.Surface
	local part = result.Instance
	if CharacterLookupModule.findHumanoid(part) then
		return "Character"
	end

	-- A transparência do Terrain não diz se ele aparece
	if part.Transparency >= 1 and not part:IsA("Terrain") then
		return "None"
	end

	local isDirtBlock = BlockHealthModule.canBeDamaged(part)
		and not BlockHealthModule.isConstruction(part)
	if isDirtBlock or DirtStripModule.isStrip(part) then
		return "Dirt"
	end

	return if ShotEffectConfig.DirtMaterials[result.Material] then "Dirt" else "Hard"
end

function ShotRayModule.cast(
	shooterCharacter: Model,
	origin: Vector3,
	displacement: Vector3
): RaycastResult?
	raycastParams.FilterDescendantsInstances = { shooterCharacter }

	while true do
		local result = workspace:Raycast(origin, displacement, raycastParams)
		if not result then
			return nil
		end

		local passThrough = findPassThrough(result.Instance)
		if not passThrough then
			return result
		end

		raycastParams:AddToFilter(passThrough)
	end
end

-- O raio com o ponto e a superfície que os efeitos usam. Chamar antes de aplicar o dano: o bloco
-- pode ser destruído e o eliminado some
function ShotRayModule.trace(shooterCharacter: Model, origin: Vector3, displacement: Vector3): Trace
	local result = ShotRayModule.cast(shooterCharacter, origin, displacement)
	if not result then
		return { EndPoint = origin + displacement, Normal = Vector3.zero, Surface = "None" }
	end

	return {
		Part = result.Instance,
		EndPoint = result.Position,
		Normal = result.Normal,
		Surface = classifySurface(result),
	}
end

return table.freeze(ShotRayModule)
