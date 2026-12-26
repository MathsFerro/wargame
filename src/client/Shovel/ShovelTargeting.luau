--!strict
-- Mira da pá: o que um golpe atingiria agora. O golpe vale para bloco e corpo; o contorno, só
-- para bloco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local MeleeRayModule = require(ReplicatedStorage.Shared.Modules.MeleeRayModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local ShovelTargeting = {}

-- O server confere a visão a partir da cabeça: a câmera pode ver algo que ela não alcança
local function canSee(head: BasePart, point: Vector3, part: Instance): boolean
	local toPoint = point - head.Position
	local direction = toPoint + toPoint.Unit * ShovelConfig.AimRayOvershoot
	local result = MeleeRayModule.cast(raycastParams, head.Position, direction)

	return result ~= nil and result.Instance == part
end

-- A peça no centro da tela ao alcance do golpe, e o ponto atingido
function ShovelTargeting.findTarget(character: Model): (BasePart?, Vector3?)
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not camera or not head or not head:IsA("BasePart") then
		return nil, nil
	end
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	-- O raio sai ao lado da cabeça, mas o alcance é contado dela
	local length = (start - head.Position).Magnitude + ShovelConfig.Range

	raycastParams.FilterDescendantsInstances = { character }
	local result = MeleeRayModule.cast(raycastParams, start, direction * length)
	if not result then
		return nil, nil
	end

	local part = result.Instance
	local isInRange = (result.Position - head.Position).Magnitude <= ShovelConfig.Range
	if not isInRange or not canSee(head, result.Position, part) then
		return nil, nil
	end

	return part, result.Position
end

function ShovelTargeting.findBlock(character: Model): BasePart?
	local part = ShovelTargeting.findTarget(character)
	if not part or not part:HasTag(BlockConfig.Tag) or BlockHealthModule.getHealth(part) <= 0 then
		return nil
	end

	return part
end

return table.freeze(ShovelTargeting)
