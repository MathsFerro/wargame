--!strict
-- Se um personagem alcança um ponto em que há um prompt: perto o bastante e à vista.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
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
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	-- Deitado, a cabeça entra em blocos e paredes, e o raio que nasce dentro da peça a ignora
	if
		CrouchPoseModule.isProne(character)
		and not SceneryModule.isVisible(root.Position, head.Position)
	then
		return false
	end

	return ReachModule.isNear(character, point, maxDistance)
		and SceneryModule.isVisible(head.Position, point)
end

return table.freeze(ReachModule)
