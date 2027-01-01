--!strict
-- Posse dos itens comprados com Robux (um Game Pass por item), sempre consultada no Roblox e
-- nunca salva. Publica em atributos do Player só para o client exibir; quem precisa decidir
-- pergunta a este service.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UnlockConfig = require(ReplicatedStorage.Shared.UnlockConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)

local config = UnlockConfig.Server

-- Consultas que faltam depois de uma janela de compra; "step" escolhe o intervalo até a próxima
type CheckCycle = { checksLeft: number, step: number }
type OwnershipObserver = (player: Player, itemId: string) -> ()

-- Só o que foi confirmado. O "não tem" não é guardado: o Roblox já faz cache, e a compra pode
-- ser feita fora do jogo ou uma consulta pode ter falhado
local ownedItems: { [Player]: { [string]: boolean } } = {}
local checkCycles: { [Player]: { [string]: CheckCycle } } = {}
local ownershipObservers: { OwnershipObserver } = {}
-- Quando cada passe foi consultado de novo pela última vez
local recheckTimes: { [Player]: { [string]: number } } = {}

local PlayerPremiumItemsService = {}

-- nil se a consulta falhou. Pausa a thread enquanto o Roblox responde
local function queryOwnership(player: Player, itemId: string): boolean?
	local passId = UnlockModule.getPassId(itemId)
	if not passId then
		return false
	end

	local cached = ownedItems[player]
	if cached and cached[itemId] then
		return true
	end

	-- "Owned" é só o passe comprado: "UserOwnsGamePassAsync" também vale durante o teste grátis
	local isOk, result = pcall(function()
		return (MarketplaceService :: any):GetPassOwnershipAsync(player, passId).Owned == true
	end)
	if not isOk then
		warn(`[Premium] falha ao consultar o passe {passId}: {result}`)
		return nil
	end

	-- O jogador pode ter saído durante a consulta
	if not result or player.Parent ~= Players then
		return false
	end

	local owned = ownedItems[player] or {}
	owned[itemId] = true
	ownedItems[player] = owned
	player:SetAttribute(UnlockModule.getOwnedAttribute(itemId), true)
	for _, observer in ownershipObservers do
		task.spawn(observer, player, itemId)
	end

	return true
end

-- Só o que já foi confirmado, sem consultar o Roblox nem pausar a thread
function PlayerPremiumItemsService.isConfirmed(player: Player, itemId: string): boolean
	local owned = ownedItems[player]

	return owned ~= nil and owned[itemId] == true
end

-- Avisa cada posse confirmada. Pode repetir, se duas consultas do mesmo item terminarem juntas
function PlayerPremiumItemsService.observeOwnership(observer: OwnershipObserver)
	table.insert(ownershipObservers, observer)
end

-- Uma falha na consulta conta como "não tem"
function PlayerPremiumItemsService.ownsItem(player: Player, itemId: string): boolean
	return queryOwnership(player, itemId) == true
end

-- Consulta de novo, sem pausar, um passe ainda não confirmado: a consulta da entrada pode ter falhado.
-- A posse que chegar é avisada aos observadores
function PlayerPremiumItemsService.recheckOwnership(player: Player, itemId: string)
	if
		not UnlockModule.getPassId(itemId) or PlayerPremiumItemsService.isConfirmed(player, itemId)
	then
		return
	end

	local times = recheckTimes[player] or {}
	local now = os.clock()
	local lastTime = times[itemId]
	if lastTime and now - lastTime < config.RecheckInterval then
		return
	end

	times[itemId] = now
	recheckTimes[player] = times
	task.spawn(queryOwnership, player, itemId)
end

-- Insiste enquanto a consulta falhar: o client não envia item bloqueado, então sem o atributo não
-- haveria um próximo pedido que consultasse de novo
local function loadItem(player: Player, itemId: string)
	for attempt = 1, config.JoinCheckAttempts do
		if queryOwnership(player, itemId) ~= nil or attempt == config.JoinCheckAttempts then
			return
		end

		task.wait(config.JoinCheckDelay)
		if player.Parent ~= Players then
			return
		end
	end
end

local function loadPlayer(player: Player)
	for itemId in UnlockConfig.PassIds do
		task.spawn(loadItem, player, itemId)
	end
end

-- Um só ciclo por jogador e item: um aviso durante ele renova as consultas em vez de ser
-- descartado, e o evento repetido pelo client não passa de uma consulta por intervalo
local function checkAfterPrompt(player: Player, itemId: string, checks: number)
	local cycles = checkCycles[player] or {}
	checkCycles[player] = cycles

	local running = cycles[itemId]
	if running then
		if checks >= running.checksLeft then
			running.checksLeft = checks
			running.step = 1
		end
		return
	end

	local cycle = { checksLeft = checks, step = 1 }
	cycles[itemId] = cycle
	while cycle.checksLeft > 0 and player.Parent == Players do
		cycle.checksLeft -= 1
		if PlayerPremiumItemsService.ownsItem(player, itemId) then
			break
		end

		-- Espera mesmo depois da última: é o que limita a frequência
		local delays = config.PurchaseCheckDelays
		local delay = delays[math.min(cycle.step, #delays)]
		cycle.step += 1
		task.wait(delay)
	end
	cycles[itemId] = nil
end

-- "wasPurchased" pode ser forjado pelo client: não é prova de posse, só decide se vale insistir.
-- Sem compra, uma consulta ainda recupera quem já tinha o passe e a consulta da entrada falhou
local function onPromptFinished(player: Player, passId: number, wasPurchased: boolean)
	local checks = if wasPurchased then #config.PurchaseCheckDelays + 1 else 1
	for itemId in UnlockConfig.PassIds do
		if UnlockModule.getPassId(itemId) == passId then
			checkAfterPrompt(player, itemId, checks)
		end
	end
end

function PlayerPremiumItemsService.init()
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPromptFinished)
	Players.PlayerAdded:Connect(loadPlayer)
	Players.PlayerRemoving:Connect(function(player)
		ownedItems[player] = nil
		checkCycles[player] = nil
		recheckTimes[player] = nil
	end)

	for _, player in Players:GetPlayers() do
		loadPlayer(player)
	end
end

return table.freeze(PlayerPremiumItemsService)
