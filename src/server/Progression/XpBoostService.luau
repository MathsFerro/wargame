--!strict
-- XP em dobro do jogador: o boost pessoal (quando começa e quando o tempo corre) e quanto a XP
-- multiplica, com ele ou com a Ração do time. O tempo restante fica no DataService. Publica o
-- estado em atributos do Player só para o client exibir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local PlayerProductsService = require(script.Parent.Parent.Player.PlayerProductsService)
local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)
local RationService = require(script.Parent.RationService)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)

local ATTRIBUTES = XpBoostConfig.Attributes

type Shown = {
	source: XpBoostConfig.Source,
	endsAt: number, -- em GetServerTimeNow
	buyerName: string?, -- só na Ração
}

-- Até onde o tempo já foi descontado, em os.clock(). Ausente com o relógio parado
local countedAt: { [Player]: number } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}
local shownStates: { [Player]: Shown } = {}
-- O boost pessoal começou e o relógio ainda não correu: o client ainda não foi avisado
local unannouncedStarts: { [Player]: boolean } = {}

local XpBoostService = {}

-- Só escreve quando muda, e não a cada desconto do tempo
local function publish(player: Player, state: Shown?)
	local shown = shownStates[player]
	local isSame = shown ~= nil
		and state ~= nil
		and shown.source == state.source
		and shown.buyerName == state.buyerName
		and math.abs(shown.endsAt - state.endsAt) < XpBoostConfig.EndsAtTolerance
	if isSame or (not shown and not state) then
		return
	end

	shownStates[player] = state :: any
	player:SetAttribute(ATTRIBUTES.BuyerName, if state then state.buyerName else nil)
	player:SetAttribute(ATTRIBUTES.Source, if state then state.source else nil)
	player:SetAttribute(ATTRIBUTES.EndsAt, if state then state.endsAt else nil)
end

-- Desconta o que o boost pessoal correu desde a última conta e o para
local function pausePersonal(player: Player)
	local lastCount = countedAt[player]
	if lastCount then
		countedAt[player] = nil
		DataService.spendXpBoost(player.UserId, os.clock() - lastCount)
	end
end

-- Segundos que restam ao boost pessoal, se o relógio dele está correndo
local function runPersonal(player: Player): number?
	if not TeamService.isPlaying(player) then
		countedAt[player] = nil
		return nil
	end

	local now = os.clock()
	local lastCount = countedAt[player]
	if lastCount then
		DataService.spendXpBoost(player.UserId, now - lastCount)
	end

	local secondsLeft = DataService.getXpBoostSeconds(player.UserId)
	if secondsLeft <= 0 then
		countedAt[player] = nil
		return nil
	end

	countedAt[player] = now
	if unannouncedStarts[player] then
		unannouncedStarts[player] = nil
		player:SetAttribute(ATTRIBUTES.StartedAt, workspace:GetServerTimeNow())
	end

	return secondsLeft
end

-- Atualiza o relógio e o que é exibido. Devolve se a XP do jogador está em dobro agora
local function sync(player: Player): boolean
	-- Enquanto a Ração vale para o jogador, o boost pessoal não corre
	local ration = RationService.getActive(player)
	if ration then
		pausePersonal(player)
		publish(player, {
			source = "Ration",
			endsAt = workspace:GetServerTimeNow() + ration.secondsLeft,
			buyerName = ration.buyerName,
		})
		return TeamService.isPlaying(player)
	end

	local secondsLeft = runPersonal(player)
	publish(
		player,
		if secondsLeft
			then { source = "Personal", endsAt = workspace:GetServerTimeNow() + secondsLeft }
			else nil
	)

	return secondsLeft ~= nil
end

-- Só os jogadores acompanhados: quem está saindo não volta a ser guardado
local function syncAll()
	for player in characterConnections do
		sync(player)
	end
end

-- O boost começa no primeiro nascimento depois da entrega: "Deploy", respawn ou Self-revive
local function onCharacterAdded(player: Player)
	if TeamService.isPlaying(player) and DataService.startXpBoost(player.UserId) then
		unannouncedStarts[player] = true
	end
	sync(player)
end

-- A compra do boost pessoal: a explicação aparece quando ele começa, e não ao somar tempo
local function onCredit(player: Player, _productId: number, product: ProductConfig.Product)
	if product.XpBoostSeconds <= 0 or not characterConnections[player] then
		return
	end

	local shown = shownStates[player]
	if not shown or shown.source ~= "Personal" then
		unannouncedStarts[player] = true
	end
	sync(player)
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	characterConnections[player] = player.CharacterAdded:Connect(function()
		onCharacterAdded(player)
	end)
end

local function removePlayer(player: Player)
	countedAt[player] = nil
	shownStates[player] = nil
	unannouncedStarts[player] = nil

	local connection = characterConnections[player]
	if not connection then
		return
	end

	characterConnections[player] = nil
	connection:Disconnect()
end

-- Quanto multiplicar a XP ganha agora. Não pausa a thread. Vários boosts nunca se multiplicam
function XpBoostService.getMultiplier(player: Player): number
	-- Quem já saiu não volta a ser acompanhado
	local isBoosted = characterConnections[player] ~= nil and sync(player)

	return if isBoosted then XpBoostConfig.Multiplier else 1
end

function XpBoostService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
	-- É também o relógio do boost pessoal: a Ração chama a cada conta do tempo dela, e na hora
	-- quando começa ou para
	RationService.observeUpdate(syncAll)
	PlayerProductsService.observeCredit(onCredit)
end

return table.freeze(XpBoostService)
