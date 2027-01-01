--!strict
-- Ração: 2x XP para o time de quem comprou. Há uma fila de compradores por time e só o da vez
-- gasta o tempo salvo, dele. Decide quem está na fila, quem é o da vez e quando cada compra é
-- anunciada. Não mexe em XP: quem multiplica é o XpBoostService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local PlayerProductsService = require(script.Parent.Parent.Player.PlayerProductsService)
local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)

export type Active = {
	buyerName: string,
	secondsLeft: number,
}

-- isExtra: a compra entrou na fila ou somou tempo à Ração que já valia
export type AnnouncementObserver = (buyer: Player, isExtra: boolean) -> ()

type Member = {
	connections: { RBXScriptConnection },
	hasSpawned: boolean, -- nasceu nesta partida
	team: Team?, -- o time em cuja fila está
	order: number?, -- a posição de ativação; sobrevive ao intervalo
	-- Uma entrada por compra ainda não anunciada: se o comprador já era o da vez quando ela chegou
	unannounced: { boolean },
}

type Usage = { buyer: Player, countedAt: number }

local members: { [Player]: Member } = {}
local inUse: { [Team]: Usage } = {}
local updateObservers: { () -> () } = {}
local announcementObservers: { AnnouncementObserver } = {}
local roundEndObservers: { () -> () } = {}
local lastOrder = 0

local RationService = {}

-- Desconta de quem é o da vez o tempo que passou desde a última conta
local function spendElapsed()
	local now = os.clock()
	for _, usage in inUse do
		DataService.spendRation(usage.buyer.UserId, now - usage.countedAt)
		usage.countedAt = now
	end
end

-- Põe o jogador na fila do time atual ou o tira dela. Trocar de time leva ao fim da outra fila
local function updateQueuePlace(player: Player, member: Member)
	local hasTime = DataService.getRationSeconds(player.UserId) > 0
	local team = if hasTime and member.hasSpawned then player.Team else nil
	if not hasTime then
		member.order = nil
	elseif team and team ~= member.team and (member.team or not member.order) then
		lastOrder += 1
		member.order = lastOrder
	end
	member.team = team
end

local function findFirst(team: Team, skipped: Player?): Player?
	local first: Player? = nil
	local firstOrder = math.huge
	for player, member in members do
		local isQueued = member.team == team and player ~= skipped
		if isQueued and member.order and member.order < firstOrder then
			first = player
			firstOrder = member.order
		end
	end

	return first
end

-- A que está em uso não é interrompida: só troca quando o comprador dela sai da fila
local function chooseBuyers()
	for team, usage in inUse do
		local member = members[usage.buyer]
		if not member or member.team ~= team then
			inUse[team] = nil
		end
	end

	for _, member in members do
		local team = member.team
		local first = if team and not inUse[team] then findFirst(team) else nil
		if team and first then
			inUse[team] = { buyer = first, countedAt = os.clock() }
		end
	end
end

local function releaseAnnouncements()
	for player, member in members do
		local team = member.team
		if not team then
			continue
		end

		local isInUse = inUse[team] ~= nil and inUse[team].buyer == player
		for index, wasInUse in member.unannounced do
			local isExtra = wasInUse or not isInUse or index > 1
			for _, observer in announcementObservers do
				observer(player, isExtra)
			end
		end
		table.clear(member.unannounced)
	end
end

local function update()
	spendElapsed()
	for player, member in members do
		updateQueuePlace(player, member)
	end
	chooseBuyers()
	-- Antes dos anúncios, para o ícone já estar publicado quando eles chegarem
	for _, observer in updateObservers do
		observer()
	end
	releaseAnnouncements()
end

local function isBuyerInUse(player: Player): boolean
	for _, usage in inUse do
		if usage.buyer == player then
			return true
		end
	end

	return false
end

local function onCredit(player: Player, _productId: number, product: ProductConfig.Product)
	local member = members[player]
	if not member or product.RationSeconds <= 0 then
		return
	end

	table.insert(member.unannounced, isBuyerInUse(player))
	update()
end

local function addPlayer(player: Player)
	if members[player] then
		return
	end

	local member: Member = { connections = {}, hasSpawned = false, unannounced = {} }
	members[player] = member
	table.insert(
		member.connections,
		player.CharacterAdded:Connect(function()
			if TeamService.isPlaying(player) then
				member.hasSpawned = true
				update()
			end
		end)
	)
	table.insert(member.connections, player:GetPropertyChangedSignal("Team"):Connect(update))
end

local function removePlayer(player: Player)
	local member = members[player]
	if not member then
		return
	end

	spendElapsed()
	members[player] = nil
	for _, connection in member.connections do
		connection:Disconnect()
	end
	update()
end

-- A Ração que vale para o jogador agora, ou nil. Só lê: não pausa a thread nem gasta tempo
function RationService.getActive(player: Player): Active?
	local team = player.Team
	local usage = if team then inUse[team] else nil
	if not team or not usage then
		return nil
	end

	local buyer = usage.buyer
	local secondsLeft = DataService.getRationSeconds(buyer.UserId) - (os.clock() - usage.countedAt)
	if secondsLeft <= 0 then
		-- Acabou antes da próxima conta: a fila não tem buraco, e já vale a do próximo
		local nextBuyer = findFirst(team, buyer)
		if not nextBuyer then
			return nil
		end
		buyer = nextBuyer
		secondsLeft = DataService.getRationSeconds(buyer.UserId)
	end

	return { buyerName = buyer.DisplayName, secondsLeft = secondsLeft }
end

-- Se a Ração do comprador ainda está em uso ou na fila daquele time
function RationService.isQueued(buyer: Player, team: Team): boolean
	local member = members[buyer]

	return member ~= nil and member.team == team
end

-- Chama a cada conta do tempo (XpBoostConfig.SampleInterval) e a cada mudança nas filas
function RationService.observeUpdate(observer: () -> ())
	table.insert(updateObservers, observer)
end

function RationService.observeAnnouncement(observer: AnnouncementObserver)
	table.insert(announcementObservers, observer)
end

function RationService.observeRoundEnd(observer: () -> ())
	table.insert(roundEndObservers, observer)
end

-- Intervalo: o tempo para e cada comprador precisa nascer de novo. A ordem de ativação fica. A
-- partida seguinte não precisa de aviso: o nascimento retoma
function RationService.endRound()
	spendElapsed()
	table.clear(inUse)
	for _, member in members do
		member.hasSpawned = false
		member.team = nil
	end
	for _, observer in roundEndObservers do
		observer()
	end
	update()
end

function RationService.init()
	PlayerProductsService.observeCredit(onCredit)
	DataService.observeSession(update)
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end

	task.spawn(function()
		while true do
			task.wait(XpBoostConfig.SampleInterval)
			update()
		end
	end)
end

return table.freeze(RationService)
