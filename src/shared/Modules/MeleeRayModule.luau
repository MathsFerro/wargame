--!strict
-- Raio do golpe corpo a corpo, o mesmo no client e no server: para no que é sólido ou em uma
-- parte do corpo de um personagem vivo, e atravessa o resto (acessórios, itens na mão, efeitos).
-- RespectCanCollide não serve, porque braços e pernas não colidem.

local MeleeRayModule = {}

local function isLivingBodyPart(part: BasePart): boolean
	local model = part.Parent
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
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

		local part = result.Instance
		if part:IsA("Terrain") or part.CanCollide or isLivingBodyPart(part) then
			return result
		end

		params:AddToFilter(part)
	end
end

return table.freeze(MeleeRayModule)
