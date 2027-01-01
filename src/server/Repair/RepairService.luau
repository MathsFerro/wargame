--!strict
-- Regra do reparo: cura, a cada hit do martelo, a construção danificada do time. Do client vem só
-- qual peça ele repara; o ritmo e as conferências são daqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local Builder = require(script.Parent.Parent.BlockPlacement.Builder)
local ConstructionService = require(script.Parent.Parent.Construction.ConstructionService)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteReachModule =
	require(ReplicatedStorage.Shared.Modules.ConstructionSiteReachModule)
local HammerRhythm = require(script.Parent.Parent.ConstructionSite.HammerRhythm)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local MovementTrail = require(script.Parent.Parent.BlockPlacement.MovementTrail)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)

export type Response = { Success: boolean, Message: string }
export type HitObserver = (player: Player) -> ()

type Repair = {
	construction: BasePart,
	character: Model,
	nextCheckTime: number, -- fora do alcance ou sem ver, só procura de novo depois disto
}

type Attempt = { player: Player, character: Model, head: BasePart, construction: BasePart }

local repairs: { [Player]: Repair } = {}
local hitObservers: { HitObserver } = {}

local RepairService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

function RepairService.stop(player: Player)
	local repair = repairs[player]
	if not repair then
		return
	end

	repairs[player] = nil
	repair.character:SetAttribute(RepairConfig.RepairingAttribute, false)
end

local function canReach(attempt: Attempt): boolean
	return ConstructionSiteReachModule.canReachConstruction({
		character = attempt.character,
		head = attempt.head,
		tolerance = BlockPlacementConfig.RangeTolerance,
		drift = MovementTrail.getDrift(attempt.player),
	}, attempt.construction)
end

-- Uma tentativa. A recusada não gasta o ritmo, que é também o da obra, e não encerra o reparo: ele
-- volta sozinho
local function strike(player: Player, repair: Repair, now: number)
	local construction = repair.construction
	local character, head = Builder.find(player)
	local canContinue = character == repair.character
		and RepairModule.isOfTeam(construction, player.Team)
		and RepairModule.isDamaged(construction)
	if not character or not head or not canContinue then
		RepairService.stop(player)
		return
	end

	local isWaiting = not Builder.hasDrawn(player, character)
		or character:GetAttribute(MovementConfig.SprintingAttribute) == true
		or ConstructionService.isRecentlyDamaged(construction)
	if isWaiting or now < repair.nextCheckTime then
		return
	end

	local attempt: Attempt =
		{ player = player, character = character, head = head, construction = construction }
	if not canReach(attempt) then
		repair.nextCheckTime = now + ConstructionSiteConfig.HitInterval
		return
	end

	HammerRhythm.spend(player, now)
	local response = ConstructionService.repair(construction)
	if not response.Success then
		return
	end

	for _, observer in hitObservers do
		observer(player)
	end
	if response.IsFull then
		RepairService.stop(player)
	end
end

-- Um só laço, sem uma thread por peça ou por jogador
local function update()
	local now = os.clock()
	for player, repair in repairs do
		if HammerRhythm.isReady(player, now) then
			strike(player, repair, now)
		end
	end
end

function RepairService.init()
	RunService.Heartbeat:Connect(update)
	Players.PlayerRemoving:Connect(function(player)
		repairs[player] = nil
	end)
end

-- Avisa quem deu cada hit aceito
function RepairService.observeHit(observer: HitObserver)
	table.insert(hitObservers, observer)
end

-- Alcance, visão, saque, pausa e corrida são conferidos a cada hit, e não aqui: falhar uma vez não
-- encerra o pedido
function RepairService.start(player: Player, construction: BasePart): Response
	RepairService.stop(player)

	local character = Builder.find(player)
	if not character then
		return reject("You can't repair right now")
	end
	if not RepairModule.isOfTeam(construction, player.Team) then
		return reject("This isn't your team's structure")
	end
	if not RepairModule.isDamaged(construction) then
		return reject("Nothing to repair")
	end

	repairs[player] = { construction = construction, character = character, nextCheckTime = 0 }
	character:SetAttribute(RepairConfig.RepairingAttribute, true)

	return { Success = true, Message = "Repairing" }
end

-- Fim da partida: as peças vão sumir
function RepairService.stopAll()
	for player in repairs do
		RepairService.stop(player)
	end
end

return table.freeze(RepairService)
