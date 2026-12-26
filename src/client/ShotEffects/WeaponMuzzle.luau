--!strict
-- Boca da arma na Tool que está na mão de um personagem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local function findGripOffset(item: ViewModelConfig.Item): CFrame?
	for _, spec in item.Parts do
		if spec.Name == ViewModelConfig.GripPartName then
			return spec.Offset
		end
	end

	return nil
end

-- Boca de cada arma a partir do Handle da Tool, que é a peça que a mão segura
local function computeMuzzleOffsets(): { [string]: Vector3 }
	local offsets = {}
	for itemId, item in ViewModelConfig.Items do
		local gripOffset = findGripOffset(item)
		if gripOffset and item.MuzzlePoint then
			offsets[itemId] = gripOffset:PointToObjectSpace(item.MuzzlePoint)
		end
	end

	return offsets
end

local muzzleOffsets = computeMuzzleOffsets()

local WeaponMuzzle = {}

-- nil se a arma não estiver na mão neste client
function WeaponMuzzle.findInHand(character: Model, weaponId: string): Vector3?
	local offset = muzzleOffsets[weaponId]
	local tool = character:FindFirstChild(weaponId)
	local handle = tool and tool:FindFirstChild("Handle")
	if not offset or not handle or not handle:IsA("BasePart") then
		return nil
	end

	return handle.CFrame:PointToWorldSpace(offset)
end

return table.freeze(WeaponMuzzle)
