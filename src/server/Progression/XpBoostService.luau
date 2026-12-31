--!strict
-- XP em dobro do jogador: quando começa, quando o tempo corre e quanto multiplica. O tempo restante
-- fica no DataService. Publica o estado em atributos do Player só para o client exibir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)

local ATTRIBUTES = XpBoostConfig.Attributes
local SOURCE: XpBoostConfig.Source = "StarterPack"

-- Até onde o tempo já foi descontado, em os.clock(). Ausente com o relógio parado
local countedAt: { [Player]: number } = {}

local XpBoostService = {}

-- A única condição para o relógio correr: uma pausa nova entra aqui
local function canRun(player: Player): boolean
	return TeamService.isPlaying(player)
end

local function publish(player: Player, secondsLeft: number?)
	player:SetAttribute(ATTRIBUTES.Source, if secondsLeft then SOURCE else nil)
	player:SetAttribute(
		ATTRIBUTES.EndsAt,
		if secondsLeft then workspace:GetServerTimeNow() + secondsLeft else nil
	)
end

local function stop(player: Player)
	if countedAt[player] then
		countedAt[player] = nil
		publish(player, nil)
	end
end

-- Desconta o tempo que passou e liga ou desliga o relógio. Devolve se o boost está valendo agora
local function sync(player: Player): boolean
	if not canRun(player) then
		stop(player)
		return false
	end

	local now = os.clock()
	local lastCount = countedAt[player]
	if lastCount then
		DataService.spendXpBoost(player.UserId, now - lastCount)
	end

	local secondsLeft = DataService.getXpBoostSeconds(player.UserId)
	if secondsLeft <= 0 then
		stop(player)
		return false
	end

	countedAt[player] = now
	-- Correndo, a hora do fim não muda
	if not lastCount then
		publish(player, secondsLeft)
	end

	return true
end

-- O boost começa no primeiro nascimento depois da entrega: "Deploy", respawn ou Self-revive
local function onCharacterAdded(player: Player)
	if canRun(player) and DataService.startXpBoost(player.UserId) then
		player:SetAttribute(ATTRIBUTES.StartedAt, workspace:GetServerTimeNow())
	end
	sync(player)
end

local function addPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		onCharacterAdded(player)
	end)
end

-- Quanto multiplicar a XP ganha agora. Não pausa a thread. Vários boosts nunca se multiplicam
function XpBoostService.getMultiplier(player: Player): number
	return if sync(player) then XpBoostConfig.Multiplier else 1
end

function XpBoostService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(function(player)
		countedAt[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end

	task.spawn(function()
		while true do
			task.wait(XpBoostConfig.SampleInterval)
			for _, player in Players:GetPlayers() do
				sync(player)
			end
		end
	end)
end

return table.freeze(XpBoostService)
