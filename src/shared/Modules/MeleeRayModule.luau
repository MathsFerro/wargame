--!strict
-- Raio do golpe corpo a corpo, o mesmo no client e no server: para no que é sólido, em uma
-- parte do corpo de um personagem vivo, em uma caixa solta ou no arame farpado, e atravessa o
-- resto (acessórios, itens na mão, efeitos e a raiz invisível de quem está deitado ou inclinado).
-- RespectCanCollide não serve, porque braços e pernas não colidem.

local ConstructionModule = require(script.Parent.ConstructionModule)
local CrouchPoseModule = require(script.Parent.CrouchPoseModule)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)
local LeanPoseModule = require(script.Parent.LeanPoseModule)

local MeleeRayModule = {}

local function isLivingBodyPart(part: BasePart): boolean
	local model = part.Parent
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
end

local function isHit(part: BasePart, ignoresPassable: boolean): boolean
	if CrouchPoseModule.isProneRoot(part) or LeanPoseModule.isLeaningRoot(part) then
		return false
	end

	if ConstructionModule.isPassable(part) then
		return not ignoresPassable
	end

	return part:IsA("Terrain")
		or part.CanCollide
		or isLivingBodyPart(part)
		or DeployableBoxModule.find(part) ~= nil
end

-- params é do tipo Exclude, com a lista já preenchida; o que for atravessado é somado a ela.
-- ignoresPassable atravessa o arame, para um golpe em quem está dentro dele
function MeleeRayModule.cast(
	params: RaycastParams,
	origin: Vector3,
	displacement: Vector3,
	ignoresPassable: boolean?
): RaycastResult?
	while true do
		local result = workspace:Raycast(origin, displacement, params)
		if not result then
			return nil
		end

		if isHit(result.Instance, ignoresPassable == true) then
			return result
		end

		params:AddToFilter(result.Instance)
	end
end

return table.freeze(MeleeRayModule)
