--!strict
-- Mira da pá: o bloco que um golpe atingiria agora. Vale para o golpe e para o contorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

-- RespectCanCollide atravessa acessórios, como o raio do server
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local ShovelTargeting = {}

-- O server confere a visão a partir da cabeça: a câmera pode ver um bloco que ela não alcança
local function canSee(head: BasePart, point: Vector3, block: Instance): boolean
	local toPoint = point - head.Position
	local direction = toPoint + toPoint.Unit * ShovelConfig.AimRayOvershoot
	local result = workspace:Raycast(head.Position, direction, raycastParams)

	return result ~= nil and result.Instance == block
end

function ShovelTargeting.findBlock(character: Model): (BasePart?, Vector3?)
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
	local result = workspace:Raycast(start, direction * length, raycastParams)
	if not result then
		return nil, nil
	end

	local block = result.Instance
	if not block:HasTag(BlockConfig.Tag) or BlockHealthModule.getHealth(block) <= 0 then
		return nil, nil
	end

	local isInRange = (result.Position - head.Position).Magnitude <= ShovelConfig.Range
	if not isInRange or not canSee(head, result.Position, block) then
		return nil, nil
	end

	return block, result.Position
end

return table.freeze(ShovelTargeting)
