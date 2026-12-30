--!strict
-- Votação do próximo mapa: um voto por jogador, que pode ser trocado até o fim. A contagem é
-- publicada ao vivo em atributos do Workspace.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)

export type Response = { Success: boolean, Message: string }

-- Vazia fora da votação
local options: { string } = {}
local votes: { [Player]: string } = {}

local MapVoteService = {}

local function countVotes(): { [string]: number }
	local counts: { [string]: number } = {}
	for _, mapId in options do
		counts[mapId] = 0
	end
	for _, mapId in votes do
		counts[mapId] += 1
	end

	return counts
end

local function publishCounts()
	for mapId, count in countVotes() do
		workspace:SetAttribute(MapConfig.VoteCountAttributePrefix .. mapId, count)
	end
end

local function drawOptions(available: { string }): { string }
	local drawn = table.clone(available)
	while #drawn > MapConfig.VoteOptionCount do
		table.remove(drawn, math.random(#drawn))
	end

	return drawn
end

function MapVoteService.open(available: { string })
	options = drawOptions(available)
	table.clear(votes)
	publishCounts()
	workspace:SetAttribute(MapConfig.VoteOptionsAttribute, table.concat(options, ","))
end

function MapVoteService.vote(player: Player, mapId: string): Response
	if #options == 0 then
		return { Success = false, Message = "Voting is closed" }
	end
	if not table.find(options, mapId) then
		return { Success = false, Message = "That map isn't an option" }
	end

	votes[player] = mapId
	publishCounts()

	return { Success = true, Message = "Vote counted" }
end

-- O vencedor, sorteado em caso de empate (inclusive sem votos). nil sem opções
function MapVoteService.close(): string?
	local winners: { string } = {}
	local best = -1
	for mapId, count in countVotes() do
		if count > best then
			best = count
			winners = { mapId }
		elseif count == best then
			table.insert(winners, mapId)
		end
	end

	options = {}
	table.clear(votes)
	workspace:SetAttribute(MapConfig.VoteOptionsAttribute, nil)

	return if #winners > 0 then winners[math.random(#winners)] else nil
end

Players.PlayerRemoving:Connect(function(player)
	if votes[player] then
		votes[player] = nil
		publishCounts()
	end
end)

return table.freeze(MapVoteService)
