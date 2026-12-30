--!strict
-- Caixas no mapa: uma por dono, de qualquer tipo, com o apoio e a vida de cada uma. O que cada
-- tipo faz (curar, dar escudo) fica na feature dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DeployableBoxPlacement = require(script.Parent.DeployableBoxPlacement)
local DeployableBoxPool = require(script.Parent.DeployableBoxPool)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

type Box = {
	model: Model,
	tag: string, -- do tipo
	team: Team,
	position: Vector3, -- centro da base
	forward: Vector3, -- sentido em que foi solta
	health: number,
	supportConnection: RBXScriptConnection?,
}

export type Info = { owner: Player, team: Team, position: Vector3 }

export type Observer = (position: Vector3) -> ()

local boxes: { [Player]: Box } = {}
local pools: { [string]: ObjectPoolModule.ObjectPool<Model> } = {}
local deployObserver: Observer? = nil
local destroyObserver: Observer? = nil

local DeployableBoxService = {}

local function findOwner(model: Instance): (Player?, Box?)
	for owner, box in boxes do
		if box.model == model then
			return owner, box
		end
	end

	return nil, nil
end

local function stopWatchingSupport(box: Box)
	if box.supportConnection then
		box.supportConnection:Disconnect()
		box.supportConnection = nil
	end
end

-- Retira a caixa sem avisar ninguém: substituída, ou o dono trocou de time ou saiu
function DeployableBoxService.remove(owner: Player)
	local box = boxes[owner]
	if not box then
		return
	end

	boxes[owner] = nil
	stopWatchingSupport(box)
	-- Devolver duas vezes entregaria a mesma caixa a dois jogadores
	if box.model.Parent then
		pools[box.tag]:Release(box.model)
	end
end

-- Retira a caixa como destruída
function DeployableBoxService.destroy(owner: Player)
	local box = boxes[owner]
	if not box then
		return
	end

	DeployableBoxService.remove(owner)
	if destroyObserver then
		destroyObserver(box.position)
	end
end

-- Retira todas, sem avisar ninguém
function DeployableBoxService.removeAll()
	for owner in boxes do
		DeployableBoxService.remove(owner)
	end
end

-- Assenta a caixa no que há abaixo do ponto. Quando o apoio é destruído, cai de novo
local function settle(owner: Player, box: Box, point: Vector3)
	stopWatchingSupport(box)

	local position, support = DeployableBoxPlacement.findSupport(point, box.forward)
	if not position or not support then
		DeployableBoxService.remove(owner)
		return
	end

	box.position = position
	-- A frente fica virada para quem soltou
	box.model:PivotTo(CFrame.lookAt(position, position - box.forward))
	box.model:SetAttribute(DeployableBoxConfig.PositionAttribute, position)

	box.supportConnection = support.Destroying:Once(function()
		-- Adiado, para o apoio destruído já ter saído do mundo
		task.defer(function()
			if boxes[owner] == box then
				settle(owner, box, box.position + Vector3.yAxis * DeployableBoxConfig.ResettleLift)
			end
		end)
	end)
end

-- direction já chega validada. Retorna a caixa que ficou no mapa. Nada aqui pode pausar a thread
function DeployableBoxService.drop(
	owner: Player,
	character: Model,
	direction: Vector3,
	kind: DeployableBoxPool.Kind
): Model?
	DeployableBoxService.remove(owner)

	local root = character:FindFirstChild("HumanoidRootPart")
	local team = owner.Team
	if not root or not root:IsA("BasePart") or not team then
		return nil
	end

	local point, forward = DeployableBoxPlacement.findDropPoint(root, direction)
	local model = pools[kind.Tag]:Acquire()
	model:PivotTo(CFrame.new(point))
	model:SetAttribute(DeployableBoxConfig.TeamAttribute, team.Name)
	model:SetAttribute(DeployableBoxConfig.HealthAttribute, DeployableBoxConfig.HitsToDestroy)

	local box: Box = {
		model = model,
		tag = kind.Tag,
		team = team,
		position = point,
		forward = forward,
		health = DeployableBoxConfig.HitsToDestroy,
	}
	boxes[owner] = box
	model:SetAttribute(
		DeployableBoxConfig.ExpiresAtAttribute,
		Workspace:GetServerTimeNow() + DeployableBoxConfig.Lifetime
	)
	settle(owner, box, point)
	-- Sem apoio, o settle já a removeu
	if boxes[owner] ~= box then
		return nil
	end

	-- Some sem aviso nem som. A comparação ignora o prazo de uma caixa que já saiu do mapa
	task.delay(DeployableBoxConfig.Lifetime, function()
		if boxes[owner] == box then
			DeployableBoxService.remove(owner)
		end
	end)

	if deployObserver then
		deployObserver(box.position)
	end

	return model
end

-- Avisa cada caixa solta que ficou no mapa
function DeployableBoxService.observeDeploy(observer: Observer)
	deployObserver = observer
end

-- Avisa cada caixa destruída. Substituída ou retirada pelo dono não conta
function DeployableBoxService.observeDestroy(observer: Observer)
	destroyObserver = observer
end

-- nil se o model não é uma caixa em uso
function DeployableBoxService.getInfo(model: Instance): Info?
	local owner, box = findOwner(model)
	if not owner or not box then
		return nil
	end

	return { owner = owner, team = box.team, position = box.position }
end

-- Se não há cenário nem bloco entre os dois pontos. Personagens e caixas não tampam
function DeployableBoxService.isVisible(from: Vector3, to: Vector3): boolean
	return DeployableBoxPlacement.isVisible(from, to)
end

-- Só inimigos do dono causam dano
function DeployableBoxService.canDamage(model: Model, attacker: Player): boolean
	local _, box = findOwner(model)

	return box ~= nil and attacker.Team ~= nil and attacker.Team ~= box.team
end

-- Um tiro ou golpe de pá
function DeployableBoxService.damage(model: Model, attacker: Player)
	local owner, box = findOwner(model)
	if not owner or not box or not DeployableBoxService.canDamage(model, attacker) then
		return
	end

	box.health -= 1
	if box.health <= 0 then
		DeployableBoxService.destroy(owner)
		return
	end

	model:SetAttribute(DeployableBoxConfig.HealthAttribute, box.health)
end

-- Uma explosão destrói de uma vez a caixa inimiga do time que a causou
function DeployableBoxService.destroyIfEnemy(model: Model, team: Team)
	local owner, box = findOwner(model)
	if owner and box and box.team ~= team then
		DeployableBoxService.destroy(owner)
	end
end

-- Dono da caixa mais próxima, do tipo e do time, a até radius da posição
function DeployableBoxService.findOwnerNear(
	kind: DeployableBoxPool.Kind,
	team: Team,
	position: Vector3,
	radius: number
): Player?
	local nearestOwner: Player? = nil
	local nearestDistance = radius
	for owner, box in boxes do
		if box.tag == kind.Tag and box.team == team then
			local distance = (position - box.position).Magnitude
			if distance <= nearestDistance then
				nearestOwner = owner
				nearestDistance = distance
			end
		end
	end

	return nearestOwner
end

function DeployableBoxService.init(kinds: { DeployableBoxPool.Kind })
	for _, kind in kinds do
		pools[kind.Tag] = DeployableBoxPool.new(kind)
	end
end

return table.freeze(DeployableBoxService)
