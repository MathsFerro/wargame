--!strict
-- Mira da pá: o que um golpe atingiria agora. O golpe vale para bloco, pilha e corpo; o
-- contorno, só para bloco e para a pilha do próprio time.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DirtPileModule = require(ReplicatedStorage.Shared.Modules.DirtPileModule)
local MeleeRayModule = require(ReplicatedStorage.Shared.Modules.MeleeRayModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local ShovelTargeting = {}

-- O server confere a visão a partir da cabeça: a câmera pode ver algo que ela não alcança
local function canSee(head: BasePart, point: Vector3, part: Instance): boolean
	local toPoint = point - head.Position
	local direction = toPoint + toPoint.Unit * ShovelConfig.AimRayOvershoot
	-- Como no server, o arame não esconde o corpo de quem está dentro dele
	local isCharacter = CharacterLookupModule.findHumanoid(part) ~= nil
	local result = MeleeRayModule.cast(raycastParams, head.Position, direction, isCharacter)
	if not result then
		return false
	end

	-- Na pilha e nas caixas, vale qualquer peça delas, como no server
	local pile = DirtPileModule.findPile(part)
	local box = DeployableBoxModule.find(part)

	return result.Instance == part
		or (pile ~= nil and DirtPileModule.findPile(result.Instance) == pile)
		or (box ~= nil and DeployableBoxModule.find(result.Instance) == box)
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

-- O que ganha contorno: o bloco, ou a pilha inteira do próprio time
function ShovelTargeting.findHighlightTarget(character: Model): Instance?
	local part = ShovelTargeting.findTarget(character)
	if not part then
		return nil
	end

	local pile = DirtPileModule.findPile(part)
	if pile then
		return if DirtPileModule.isTeamPile(Players.LocalPlayer, pile) then pile else nil
	end

	if not part:HasTag(BlockConfig.Tag) or BlockHealthModule.getHealth(part) <= 0 then
		return nil
	end

	return part
end

return table.freeze(ShovelTargeting)
