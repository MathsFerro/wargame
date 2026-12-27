--!strict
-- Caixas médicas no mapa: uma por dono, com o apoio, a vida e a área de cada uma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local MedKitPlacement = require(script.Parent.MedKitPlacement)
local MedKitPool = require(script.Parent.MedKitPool)

type MedKit = {
	model: Model,
	team: Team,
	position: Vector3, -- centro da base
	forward: Vector3, -- sentido em que foi solta
	health: number,
	supportConnection: RBXScriptConnection?,
}

export type DeployObserver = (position: Vector3) -> ()

export type DestroyObserver = (position: Vector3) -> ()

local medKits: { [Player]: MedKit } = {}
local deployObserver: DeployObserver? = nil
local destroyObserver: DestroyObserver? = nil

local MedKitService = {}

local function findOwner(model: Model): (Player?, MedKit?)
	for owner, medKit in medKits do
		if medKit.model == model then
			return owner, medKit
		end
	end

	return nil, nil
end

local function stopWatchingSupport(medKit: MedKit)
	if medKit.supportConnection then
		medKit.supportConnection:Disconnect()
		medKit.supportConnection = nil
	end
end

function MedKitService.remove(owner: Player)
	local medKit = medKits[owner]
	if not medKit then
		return
	end

	medKits[owner] = nil
	stopWatchingSupport(medKit)
	MedKitPool.release(medKit.model)
end

-- Assenta a caixa no que há abaixo do ponto. Quando o apoio é destruído, cai de novo
local function settle(owner: Player, medKit: MedKit, point: Vector3)
	stopWatchingSupport(medKit)

	local position, support = MedKitPlacement.findSupport(point, medKit.forward)
	if not position or not support then
		MedKitService.remove(owner)
		return
	end

	medKit.position = position
	-- O fecho fica virado para quem soltou
	medKit.model:PivotTo(CFrame.lookAt(position, position - medKit.forward))
	medKit.model:SetAttribute(MedKitConfig.PositionAttribute, position)

	medKit.supportConnection = support.Destroying:Once(function()
		-- Adiado, para o apoio destruído já ter saído do mundo
		task.defer(function()
			if medKits[owner] == medKit then
				settle(owner, medKit, medKit.position + Vector3.yAxis * MedKitConfig.ResettleLift)
			end
		end)
	end)
end

-- direction já chega validada. Nada aqui pode pausar a thread
function MedKitService.drop(owner: Player, character: Model, direction: Vector3)
	MedKitService.remove(owner)

	local root = character:FindFirstChild("HumanoidRootPart")
	local team = owner.Team
	if not root or not root:IsA("BasePart") or not team then
		return
	end

	local point, forward = MedKitPlacement.findDropPoint(root, direction)
	local model = MedKitPool.acquire(CFrame.new(point))
	model:SetAttribute(MedKitConfig.TeamAttribute, team.Name)
	model:SetAttribute(MedKitConfig.HealthAttribute, MedKitConfig.HitsToDestroy)

	local medKit: MedKit = {
		model = model,
		team = team,
		position = point,
		forward = forward,
		health = MedKitConfig.HitsToDestroy,
	}
	medKits[owner] = medKit
	settle(owner, medKit, point)
	-- Sem apoio, o settle já a removeu
	if medKits[owner] == medKit and deployObserver then
		deployObserver(medKit.position)
	end
end

-- Avisa cada caixa solta que ficou no mapa
function MedKitService.observeDeploy(observer: DeployObserver)
	deployObserver = observer
end

-- Avisa cada caixa destruída por inimigos. Substituída ou retirada pelo dono não conta
function MedKitService.observeDestroy(observer: DestroyObserver)
	destroyObserver = observer
end

-- Só inimigos do dono causam dano
function MedKitService.canDamage(model: Model, attacker: Player): boolean
	local _, medKit = findOwner(model)

	return medKit ~= nil and attacker.Team ~= nil and attacker.Team ~= medKit.team
end

-- Um tiro ou golpe de pá
function MedKitService.damage(model: Model, attacker: Player)
	local owner, medKit = findOwner(model)
	if not owner or not medKit or not MedKitService.canDamage(model, attacker) then
		return
	end

	medKit.health -= 1
	if medKit.health <= 0 then
		MedKitService.remove(owner)
		if destroyObserver then
			destroyObserver(medKit.position)
		end
		return
	end

	model:SetAttribute(MedKitConfig.HealthAttribute, medKit.health)
end

-- Diz se a posição está na área de alguma caixa do time
function MedKitService.isInArea(team: Team, position: Vector3): boolean
	for _, medKit in medKits do
		if medKit.team == team and (position - medKit.position).Magnitude <= MedKitConfig.Radius then
			return true
		end
	end

	return false
end

return table.freeze(MedKitService)
