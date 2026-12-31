--!strict
-- Regra das obras: abre, conta os hits do dono e dos aliados, conclui e desfaz a que ficou parada.
-- Do client vem só qual obra ele está batendo; o ritmo e as conferências são daqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local Builder = require(script.Parent.Parent.BlockPlacement.Builder)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionService = require(script.Parent.Parent.Construction.ConstructionService)
local ConstructionSite = require(script.Parent.ConstructionSite)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteReachModule =
	require(ReplicatedStorage.Shared.Modules.ConstructionSiteReachModule)
local MovementTrail = require(script.Parent.Parent.BlockPlacement.MovementTrail)
local PlacedRegistry = require(script.Parent.Parent.BlockPlacement.PlacedRegistry)

export type Response = { Success: boolean, Message: string }
export type HitObserver = (player: Player) -> ()
-- owner é nil se o dono já saiu; base é o pé da peça
export type CompletionObserver = (owner: Player?, base: Vector3) -> ()

type Site = ConstructionSite.ConstructionSite
type Hammering = { site: Site, character: Model }

local sites: { [BasePart]: Site } = {}
local hammerings: { [Player]: Hammering } = {}
-- Sobrevive à troca de obra e ao parar, para nada disso acelerar os hits
local nextHitTimes: { [Player]: number } = {}
local hitObservers: { HitObserver } = {}
local hammeringObservers: { HitObserver } = {}
local completionObservers: { CompletionObserver } = {}

local ConstructionSiteService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function notify(observers: { HitObserver }, player: Player)
	for _, observer in observers do
		observer(player)
	end
end

function ConstructionSiteService.stopHammering(player: Player)
	local hammering = hammerings[player]
	if not hammering then
		return
	end

	hammerings[player] = nil
	hammering.character:SetAttribute(ConstructionSiteConfig.HammeringAttribute, false)
	notify(hammeringObservers, player)
end

-- A obra deixa de valer, e quem batia nela para
local function forget(site: Site)
	sites[site.part] = nil
	for player, hammering in hammerings do
		if hammering.site == site then
			ConstructionSiteService.stopHammering(player)
		end
	end
end

-- O que passar do máximo carregado se perde, e o dono fora do servidor não recebe
local function expire(site: Site)
	forget(site)
	site.part:Destroy()

	local owner = Players:GetPlayerByUserId(site.owner.userId)
	if owner then
		BlockInventoryService.add(owner, site.construction.Cost)
	end
end

-- Jogador ou caixa solta no lugar. Sem as folgas de quem posiciona andando ou pulando: aqui basta
-- esperar o próximo hit, e com elas alguém poderia ficar preso na peça
local function isOccupied(site: Site, character: Model): boolean
	local construction = site.construction

	return BlockSpaceModule.isOccupied(ConstructionSiteModule.getVolume(site.part), construction, {
		character = character,
		jumpTolerance = 0,
		drift = Vector3.zero,
		isIgnored = construction.IgnoresBuilder,
		step = construction.BuilderStep or 0,
	})
end

local function complete(site: Site)
	local volume = ConstructionSiteModule.getVolume(site.part)
	forget(site)
	PlacedRegistry.replace(
		site.part,
		ConstructionService.create(site.owner, site.construction, volume.cframe)
	)

	local owner = Players:GetPlayerByUserId(site.owner.userId)
	local base = volume.cframe.Position - Vector3.yAxis * volume.size.Y / 2
	for _, observer in completionObservers do
		observer(owner, base)
	end
end

local function canHit(player: Player, character: Model, head: BasePart, site: Site): boolean
	return Builder.hasDrawn(player, character)
		and ConstructionSiteReachModule.canReach({
			character = character,
			head = head,
			maxDistance = ConstructionSiteModule.getReach(site.part)
				+ BlockPlacementConfig.RangeTolerance,
			drift = MovementTrail.getDrift(player),
		}, ConstructionSiteModule.getVolume(site.part))
end

-- Uma batida. A que não vale também gasta o intervalo, o que limita o custo das consultas
local function strike(player: Player, hammering: Hammering, now: number)
	local site = hammering.site
	local character, head = Builder.find(player)
	local canContinue = character == hammering.character
		and ConstructionSiteModule.isOfTeam(site.part, player.Team)
	if not character or not head or not canContinue then
		ConstructionSiteService.stopHammering(player)
		return
	end

	nextHitTimes[player] = now + ConstructionSiteConfig.HitInterval
	if not canHit(player, character, head, site) then
		return
	end

	if site:isLastHit() and isOccupied(site, character) then
		site:setBlocker(player)
		return
	end

	notify(hitObservers, player)
	if site:isLastHit() then
		complete(site)
		return
	end
	site:addHit()
end

-- O vermelho some quando o lugar libera, mesmo sem ninguém batendo
local function refreshBlock(site: Site, now: number)
	local blocker = site:findDueBlocker(now)
	if not blocker then
		return
	end

	local character = CharacterModule.findAlive(blocker)
	local isStillBlocked = character ~= nil and isOccupied(site, character)
	site:setBlocker(if isStillBlocked then blocker else nil)
end

-- Um só laço, sem uma thread por obra ou por jogador: nada fica correndo depois que eles saem
local function update()
	local now = os.clock()
	for player, hammering in hammerings do
		if now >= nextHitTimes[player] then
			strike(player, hammering, now)
		end
	end

	for _, site in sites do
		if site:isExpired(now) then
			expire(site)
			continue
		end
		refreshBlock(site, now)
	end
end

function ConstructionSiteService.init()
	RunService.Heartbeat:Connect(update)
	Players.PlayerRemoving:Connect(function(player)
		-- Sem avisar os observadores: eles também estão esquecendo o jogador
		hammerings[player] = nil
		nextHitTimes[player] = nil
	end)
end

-- Avisa quem deu cada hit aceito
function ConstructionSiteService.observeHit(observer: HitObserver)
	table.insert(hitObservers, observer)
end

-- Avisa quando um jogador começa e quando para de bater
function ConstructionSiteService.observeHammering(observer: HitObserver)
	table.insert(hammeringObservers, observer)
end

function ConstructionSiteService.observeCompletion(observer: CompletionObserver)
	table.insert(completionObservers, observer)
end

function ConstructionSiteService.canOpen(player: Player): boolean
	return ConstructionSiteModule.countOwned(player.UserId) < ConstructionSiteConfig.MaxPerPlayer
end

-- O lugar, a terra e os limites já foram conferidos por quem chama. cframe é o centro do volume
function ConstructionSiteService.open(
	player: Player,
	head: BasePart,
	construction: ConstructionConfig.Construction,
	cframe: CFrame
)
	-- Pelo encaixe, a peça pode ficar além do alcance: quem a posicionou não precisa se aproximar
	local distance = ConstructionSiteReachModule.getDistance(
		{ cframe = cframe, size = construction.Size },
		head.Position
	)
	-- O time é gravado agora: a obra continua no original se o dono trocar de time ou sair
	local site = ConstructionSite.new({
		userId = player.UserId,
		teamName = if player.Team then player.Team.Name else nil,
	}, construction, cframe, math.max(ConstructionSiteConfig.Range, distance))
	sites[site.part] = site
	PlacedRegistry.add(site.part)

	-- Posicionar já é uma batida
	local nextHitTime = os.clock() + ConstructionSiteConfig.HitInterval
	nextHitTimes[player] = math.max(nextHitTimes[player] or 0, nextHitTime)
end

-- Alcance, visão e saque são conferidos a cada hit, e não aqui: falhar uma vez não encerra o pedido
function ConstructionSiteService.startHammering(player: Player, part: BasePart): Response
	ConstructionSiteService.stopHammering(player)

	local site = sites[part]
	local character = Builder.find(player)
	if not site or not character then
		return reject("You can't build this right now")
	end
	if not ConstructionSiteModule.isOfTeam(part, player.Team) then
		return reject("This isn't your team's structure")
	end

	hammerings[player] = { site = site, character = character }
	nextHitTimes[player] = nextHitTimes[player] or 0
	character:SetAttribute(ConstructionSiteConfig.HammeringAttribute, true)
	notify(hammeringObservers, player)

	return { Success = true, Message = "Building" }
end

-- Fim da partida: somem sem devolver a terra
function ConstructionSiteService.removeAll()
	for _, site in sites do
		forget(site)
		site.part:Destroy()
	end
end

return table.freeze(ConstructionSiteService)
