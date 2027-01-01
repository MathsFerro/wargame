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
local HammerRhythm = require(script.Parent.HammerRhythm)
local MovementTrail = require(script.Parent.Parent.BlockPlacement.MovementTrail)
local PlacedRegistry = require(script.Parent.Parent.BlockPlacement.PlacedRegistry)

export type Response = { Success: boolean, Message: string }
export type Order = {
	construction: ConstructionConfig.Construction,
	cframe: CFrame, -- o centro do volume da peça
	point: Vector3, -- o mirado, já validado
}
-- O que uma batida de quem não é jogador fez: contou, deixou a peça pronta, esbarrou no lugar ocupado
-- ou não achou mais a obra
export type StrikeResult = "Hit" | "Done" | "Blocked" | "Gone"
export type HitObserver = (player: Player) -> ()
-- owner é nil se o dono já saiu; base é o pé da peça
export type CompletionObserver = (owner: Player?, base: Vector3) -> ()

type Site = ConstructionSite.ConstructionSite
type Hammering = { site: Site, character: Model }

local sites: { [BasePart]: Site } = {}
local hammerings: { [Player]: Hammering } = {}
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

-- Retorna a peça pronta
local function complete(site: Site): BasePart
	local volume = ConstructionSiteModule.getVolume(site.part)
	local piece = ConstructionService.create(site.owner, site.construction, volume.cframe)
	forget(site)
	PlacedRegistry.replace(site.part, piece)

	local owner = Players:GetPlayerByUserId(site.owner.userId)
	local base = volume.cframe.Position - Vector3.yAxis * volume.size.Y / 2
	for _, observer in completionObservers do
		observer(owner, base)
	end

	return piece
end

local function canHit(player: Player, character: Model, head: BasePart, site: Site): boolean
	return Builder.hasDrawn(player, character)
		and ConstructionSiteReachModule.canReach({
			character = character,
			head = head,
			tolerance = BlockPlacementConfig.RangeTolerance,
			drift = MovementTrail.getDrift(player),
		}, site.part)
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

	HammerRhythm.spend(player, now)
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
		if HammerRhythm.isReady(player, now) then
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
	HammerRhythm.init()
	RunService.Heartbeat:Connect(update)
	Players.PlayerRemoving:Connect(function(player)
		-- Sem avisar os observadores: eles também estão esquecendo o jogador
		hammerings[player] = nil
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

local function openSite(owner: ConstructionService.Owner, order: Order): Site
	local site = ConstructionSite.new(owner, {
		construction = order.construction,
		cframe = order.cframe,
		point = order.point,
	})
	sites[site.part] = site
	PlacedRegistry.add(site.part)

	return site
end

-- O lugar, a terra e os limites já foram conferidos por quem chama
function ConstructionSiteService.open(player: Player, order: Order)
	-- O time é gravado agora: a obra continua no original se o dono trocar de time ou sair
	openSite({
		userId = player.UserId,
		teamName = if player.Team then player.Team.Name else nil,
	}, order)

	-- Posicionar já é uma batida
	HammerRhythm.spend(player, os.clock())
end

-- A obra de quem não é jogador, como um bot. O lugar e os limites já foram conferidos por quem chama
function ConstructionSiteService.openAs(owner: ConstructionService.Owner, order: Order): BasePart
	return openSite(owner, order).part
end

-- Uma batida de quem não é jogador. O ritmo, o alcance e o time são de quem chama; aqui, só a obra e o
-- lugar dela. Com a peça pronta, retorna também ela
function ConstructionSiteService.strikeAs(
	part: BasePart,
	character: Model
): (StrikeResult, BasePart?)
	local site = sites[part]
	if not site then
		return "Gone", nil
	end
	if not site:isLastHit() then
		site:addHit()
		return "Hit", nil
	end
	if isOccupied(site, character) then
		return "Blocked", nil
	end

	return "Done", complete(site)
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
