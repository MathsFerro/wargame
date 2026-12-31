--!strict
-- Em qual obra o jogador local bate agora: a mirada ou, sem nenhuma, a que ele acabou de posicionar.
-- Os raios não acham as obras, então a conta é feita com o volume de cada uma.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteReachModule =
	require(ReplicatedStorage.Shared.Modules.ConstructionSiteReachModule)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

type Aim = { character: Model, head: BasePart, start: Vector3, direction: Vector3 }

local player = Players.LocalPlayer

-- RespectCanCollide atravessa acessórios
local solidParams = RaycastParams.new()
solidParams.FilterType = Enum.RaycastFilterType.Exclude
solidParams.RespectCanCollide = true

-- Para onde o jogador olhava no último toque que posicionou
local lastPlacement: { direction: Vector3, time: number }? = nil
local recent: { site: BasePart, direction: Vector3 }? = nil

local SiteTargeting = {}

local function canReach(aim: Aim, site: BasePart): boolean
	return ConstructionSiteReachModule.canReach({
		character = aim.character,
		head = aim.head,
		maxDistance = ConstructionSiteModule.getReach(site),
	}, ConstructionSiteModule.getVolume(site))
end

local function findAimDistance(aim: Aim, site: BasePart, isHeld: boolean): number?
	local margin = ConstructionSiteConfig.AimMargin
		+ (if isHeld then ConstructionSiteConfig.AimRelease else 0)
	local volume = VolumeModule.expand(ConstructionSiteModule.getVolume(site), margin)

	return ConstructionSiteModule.castRay(volume, aim.start, aim.direction)
end

local function hasSolidBefore(aim: Aim, distance: number): boolean
	solidParams.FilterDescendantsInstances = { aim.character }

	return workspace:Raycast(aim.start, aim.direction * distance, solidParams) ~= nil
end

-- A mais próxima sob a mira
local function findAimed(aim: Aim, held: BasePart?): BasePart?
	local best: BasePart? = nil
	local bestDistance = math.huge
	for _, site in ConstructionSiteModule.getAll() do
		if not ConstructionSiteModule.isOfTeam(site, player.Team) then
			continue
		end

		local distance = findAimDistance(aim, site, site == held)
		if distance and distance < bestDistance and canReach(aim, site) then
			best, bestDistance = site, distance
		end
	end

	return if best and not hasSolidBefore(aim, bestDistance) then best else nil
end

-- Logo depois do toque, a mira muitas vezes não fica em cima da obra: numa ponte, olha para o vazio
local function findRecent(aim: Aim): BasePart?
	if not recent then
		return nil
	end

	local site = recent.site
	if not ConstructionSiteModule.isSite(site) then
		recent = nil
		return nil
	end

	local isLookingThere = aim.direction:Angle(recent.direction)
		<= ConstructionSiteConfig.RecentAimAngle
	local isAvailable = isLookingThere
		and ConstructionSiteModule.isOfTeam(site, player.Team)
		and canReach(aim, site)

	return if isAvailable then site else nil
end

-- held é a obra do frame anterior, que demora um pouco mais a soltar
function SiteTargeting.find(character: Model, held: BasePart?): BasePart?
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	if not camera or not head or not head:IsA("BasePart") then
		return nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	local aim: Aim = { character = character, head = head, start = start, direction = direction }

	return findAimed(aim, held) or findRecent(aim)
end

function SiteTargeting.notePlacement()
	local camera = workspace.CurrentCamera
	if camera then
		lastPlacement = { direction = camera.CFrame.LookVector, time = os.clock() }
	end
end

CollectionService:GetInstanceAddedSignal(ConstructionSiteConfig.Tag):Connect(function(site)
	local isOwn = site:GetAttribute(ConstructionSiteConfig.OwnerAttribute) == player.UserId
	local placement = lastPlacement
	if not isOwn or not placement then
		return
	end

	-- Uma obra antiga que volta pelo streaming não é a do toque
	if os.clock() - placement.time <= ConstructionSiteConfig.PlacementMemory then
		recent = { site = site :: BasePart, direction = placement.direction }
	end
end)

return table.freeze(SiteTargeting)
