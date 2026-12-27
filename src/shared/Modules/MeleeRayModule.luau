--!strict
-- Raio do golpe corpo a corpo, o mesmo no client e no server: para no que é sólido ou em uma
-- parte do corpo de um personagem vivo ou em uma caixa solta, e atravessa o resto (acessórios,
-- itens na mão, efeitos e a raiz invisível de quem está deitado).
-- RespectCanCollide não serve, porque braços e pernas não colidem.

local CrouchPoseModule = require(script.Parent.CrouchPoseModule)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)

local MeleeRayModule = {}

local function isLivingBodyPart(part: BasePart): boolean
	local model = part.Parent
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
end

local function isHit(part: BasePart): boolean
	if CrouchPoseModule.isProneRoot(part) then
		return false
	end

	return part:IsA("Terrain")
		or part.CanCollide
		or isLivingBodyPart(part)
		or DeployableBoxModule.find(part) ~= nil
end

-- params é do tipo Exclude, com a lista já preenchida; o que for atravessado é somado a ela
function MeleeRayModule.cast(
	params: RaycastParams,
	origin: Vector3,
	displacement: Vector3
): RaycastResult?
	while true do
		local result = workspace:Raycast(origin, displacement, params)
		if not result then
			return nil
		end

		if isHit(result.Instance) then
			return result
		end

		params:AddToFilter(result.Instance)
	end
end

return table.freeze(MeleeRayModule)
