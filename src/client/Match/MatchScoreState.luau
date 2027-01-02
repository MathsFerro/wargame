--!strict
-- Placar de capturas, tempo restante e mapa da partida, pelo que o server publica. Leitura única
-- para o placar do HUD, a escolha de time (capturas) e o Scoreboard (mapa).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local findMap = require(script.Parent.Parent.Map.findMap)

local MatchScoreState = {}

-- Zero enquanto o time ou o placar dele ainda não chegou
function MatchScoreState.getCaptures(teamName: string): number
	local team = Teams:FindFirstChild(teamName)
	local captures = if team then team:GetAttribute(FlagConfig.ScoreAttribute) else nil

	return if type(captures) == "number" then captures else 0
end

-- Avisa a cada mudança no placar de qualquer time. Espera os times do jogo existirem
function MatchScoreState.onCapturesChanged(callback: () -> ()): { RBXScriptConnection }
	local connections: { RBXScriptConnection } = {}
	for _, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name)
		local signal = team:GetAttributeChangedSignal(FlagConfig.ScoreAttribute)
		table.insert(connections, signal:Connect(callback))
	end

	return connections
end

-- Segundos até o fim da partida, para cima. Fora dela o fim publicado já passou: fica em zero
-- now: workspace:GetServerTimeNow()
function MatchScoreState.getRemainingSeconds(now: number): number
	local endsAt = workspace:GetAttribute(MatchConfig.EndsAtAttribute)
	local isPlaying = workspace:GetAttribute(MatchConfig.StateAttribute)
		== MatchConfig.States.Playing
	if not isPlaying or type(endsAt) ~= "number" then
		return 0
	end

	return math.max(0, math.ceil(endsAt - now))
end

-- nil enquanto a terra do mapa não chegou ao aparelho
function MatchScoreState.getMapName(): string?
	local mound = workspace:FindFirstChild(BlockConfig.Mound.ModelName)
	local mapId = if mound then mound:GetAttribute(MapConfig.MapIdAttribute) else nil
	local map = if type(mapId) == "string" then findMap(mapId) else nil

	return if map then map.Name else nil
end

return table.freeze(MatchScoreState)
