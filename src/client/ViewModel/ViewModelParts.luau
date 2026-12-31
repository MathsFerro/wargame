--!strict
-- O que as animações de peças da 1ª pessoa têm em comum: achar as peças de um item recém-montado,
-- movê-las a partir do repouso e apontar um braço para onde a mão está.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

-- base é a posição de repouso, a partir do pivô do item
export type Moving = { part: BasePart, base: CFrame }

local ViewModelParts = {}

-- O modelo precisa estar com o pivô na origem. A manga e a faixa têm o nome do braço, e se movem
-- com ele
function ViewModelParts.collect(model: Model, names: { string }): { Moving }
	local moving: { Moving } = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and table.find(names, part.Name) then
			table.insert(moving, { part = part, base = part.CFrame })
		end
	end

	return moving
end

-- pivot é a posição do item neste frame
function ViewModelParts.move(moving: { Moving }, pivot: CFrame, transform: CFrame)
	for _, entry in moving do
		entry.part.CFrame = pivot * transform * entry.base
	end
end

function ViewModelParts.findArm(item: ViewModelConfig.Item, limb: string): ViewModelConfig.ArmSpec
	for _, spec in item.Arms do
		if spec.Limb == limb then
			return spec
		end
	end

	error(`item "{item.ToolName}" sem o braço "{limb}"`)
end

-- O que leva o braço do repouso até a mão em hand, com o cotovelo parado
function ViewModelParts.pointArm(arm: ViewModelConfig.ArmSpec, hand: Vector3): CFrame
	return CFrame.lookAt(hand, arm.Elbow) * CFrame.lookAt(arm.Hand, arm.Elbow):Inverse()
end

return table.freeze(ViewModelParts)
