--!strict
-- Se um personagem alcança um ponto em que há um prompt: perto o bastante e à vista.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local ReachModule = {}

function ReachModule.isNear(character: Model, point: Vector3, maxDistance: number): boolean
	local root = character:FindFirstChild("HumanoidRootPart")

	return root ~= nil and root:IsA("BasePart") and (root.Position - point).Magnitude <= maxDistance
end

function ReachModule.canReach(
	character: Model,
	head: BasePart,
	point: Vector3,
	maxDistance: number
): boolean
	-- Deitado ou inclinado, a cabeça pode entrar em blocos e paredes
	if not LeanSpaceModule.isHeadClear(character, head) then
		return false
	end

	return ReachModule.isNear(character, point, maxDistance)
		and SceneryModule.isVisible(head.Position, point)
end

return table.freeze(ReachModule)
