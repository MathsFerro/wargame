--!strict
-- Qual construção danificada do time o jogador local mira agora, ao alcance do martelo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteReachModule =
	require(ReplicatedStorage.Shared.Modules.ConstructionSiteReachModule)
local DamagedConstructions = require(script.Parent.DamagedConstructions)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)

type Aim = { character: Model, head: BasePart, start: Vector3, direction: Vector3 }

local player = Players.LocalPlayer

-- RespectCanCollide atravessa acessórios, e também o arame, que é procurado pelo volume
local solidParams = RaycastParams.new()
solidParams.FilterType = Enum.RaycastFilterType.Exclude
solidParams.RespectCanCollide = true

local RepairTargeting = {}

local function canRepair(aim: Aim, construction: BasePart): boolean
	return DamagedConstructions.isDamaged(construction)
		and RepairModule.isOfTeam(construction, player.Team)
		and ConstructionSiteReachModule.canReachConstruction({
			character = aim.character,
			head = aim.head,
		}, construction)
end

local function castVolume(aim: Aim, construction: BasePart): number?
	local volume = ConstructionModule.findVolume(construction)

	return if volume then ConstructionSiteModule.castRay(volume, aim.start, aim.direction) else nil
end

-- A peça mirada pelo volume (arame e escada) mais próxima, sem nada sólido antes dela. A escada fica
-- encostada em uma face, e a frente do volume dela vem sempre antes do que está atrás dos degraus
local function findByVolume(aim: Aim, solidDistance: number): BasePart?
	local best: BasePart? = nil
	local bestDistance = solidDistance
	for construction in DamagedConstructions.getAimedByVolume() do
		local distance = castVolume(aim, construction)
		if distance and distance < bestDistance and canRepair(aim, construction) then
			best, bestDistance = construction, distance
		end
	end

	return best
end

function RepairTargeting.find(character: Model): BasePart?
	-- Sem nada danificado, nem lança os raios
	if next(DamagedConstructions.getAll()) == nil then
		return nil
	end

	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	if not camera or not head or not head:IsA("BasePart") then
		return nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	local aim: Aim = { character = character, head = head, start = start, direction = direction }
	solidParams.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(start, direction * RepairConfig.AimDistance, solidParams)

	local aimedByVolume = findByVolume(aim, if hit then hit.Distance else RepairConfig.AimDistance)
	if aimedByVolume or not hit then
		return aimedByVolume
	end

	local aimed = ConstructionModule.findRoot(hit.Instance :: BasePart)

	return if canRepair(aim, aimed) then aimed else nil
end

return table.freeze(RepairTargeting)
