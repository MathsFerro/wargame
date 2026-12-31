--!strict
-- Mira da pá: o que um golpe atingiria agora. O golpe vale para bloco, caixa e corpo; o
-- contorno, só para bloco e para a Caixa de Terra do próprio time.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DirtBoxModule = require(ReplicatedStorage.Shared.Modules.DirtBoxModule)
local DirtStripModule = require(ReplicatedStorage.Shared.Modules.DirtStripModule)
local MeleeRayModule = require(ReplicatedStorage.Shared.Modules.MeleeRayModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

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

	-- A faixa é grande: ver outro ponto dela não basta, e o server recusaria o golpe
	if DirtStripModule.isStrip(part) then
		return result.Instance == part
			and (result.Position - point).Magnitude <= ShovelConfig.HitPointTolerance
	end

	-- Nas caixas e construções, vale qualquer peça delas, como no server
	local box = DeployableBoxModule.find(part)
	local root = ConstructionModule.findRoot(part :: BasePart)

	return ConstructionModule.findRoot(result.Instance :: BasePart) == root
		or (box ~= nil and DeployableBoxModule.find(result.Instance) == box)
end

-- A peça no centro da tela ao alcance do golpe, o ponto atingido e a normal da face
function ShovelTargeting.findTarget(character: Model): (BasePart?, Vector3?, Vector3?)
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not camera or not head or not head:IsA("BasePart") then
		return nil, nil, nil
	end
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil, nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	-- O raio sai ao lado da cabeça, mas o alcance é contado dela
	local length = (start - head.Position).Magnitude + ShovelConfig.Range

	raycastParams.FilterDescendantsInstances = { character }
	local result = MeleeRayModule.cast(raycastParams, start, direction * length)
	if not result then
		return nil, nil, nil
	end

	local part = result.Instance
	local isInRange = (result.Position - head.Position).Magnitude <= ShovelConfig.Range
	if not isInRange or not canSee(head, result.Position, part) then
		return nil, nil, nil
	end

	return part, result.Position, result.Normal
end

-- O que ganha contorno: o bloco, ou a Caixa de Terra inteira do próprio time. Quando nenhuma peça
-- sozinha tem o tamanho certo, retorna o volume: o da célula mirada em uma faixa do monte e o da
-- construção feita de várias peças
function ShovelTargeting.findHighlightTarget(character: Model): (Instance?, VolumeModule.Volume?)
	local part, point, normal = ShovelTargeting.findTarget(character)
	if not part or not point or not normal then
		return nil
	end

	if DirtStripModule.isStrip(part) then
		local center = BlockGridModule.toPosition(BlockGridModule.toStruckCell(point, normal))

		return nil, { cframe = CFrame.new(center), size = Vector3.one * BlockConfig.BlockSize }
	end

	local box = DirtBoxModule.findTeamBox(Players.LocalPlayer, part)
	if box then
		return box
	end

	local block = ConstructionModule.findRoot(part)
	if not block:HasTag(BlockConfig.Tag) or BlockHealthModule.getHealth(block) <= 0 then
		return nil
	end

	local volume = ConstructionModule.findSolidVolume(block)
	if volume then
		return nil, volume
	end

	return block
end

return table.freeze(ShovelTargeting)
