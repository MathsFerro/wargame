--!strict
-- Regra de entrada: escolhe o time pelo tamanho de cada um e pelos amigos que já estão nele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

-- Um valor por time, na ordem de TeamConfig.Teams
export type PerTeam = { number }

local random = Random.new()

local TeamAssigner = {}

local function getOtherIndex(index: number): number
	return if index == 1 then 2 else 1
end

local function hasRoom(counts: PerTeam, index: number): boolean
	return counts[index] < TeamConfig.MaxPlayersPerTeam
end

local function findSmallestIndex(counts: PerTeam): number
	if counts[1] == counts[2] then
		return random:NextInteger(1, 2)
	end

	return if counts[1] < counts[2] then 1 else 2
end

local function canFollowFriends(counts: PerTeam, index: number): boolean
	local advantage = counts[index] + 1 - counts[getOtherIndex(index)]

	return hasRoom(counts, index) and advantage <= TeamConfig.MaxFriendAdvantage
end

-- Retorna o índice do time, ou nil se os dois estiverem cheios
function TeamAssigner.chooseTeam(counts: PerTeam, friendCounts: PerTeam): number?
	local index = findSmallestIndex(counts)

	if friendCounts[1] ~= friendCounts[2] then
		local friendIndex = if friendCounts[1] > friendCounts[2] then 1 else 2
		index = if canFollowFriends(counts, friendIndex)
			then friendIndex
			else getOtherIndex(friendIndex)
	end

	return if hasRoom(counts, index) then index else nil
end

-- Sorteia os times de novo: um jogador por vez, em ordem aleatória, pela mesma regra da entrada.
-- Quem não couber em nenhum fica fora da resposta
function TeamAssigner.drawTeams(
	players: { Player },
	getFriends: (player: Player) -> { Player }
): { [Player]: number }
	local order = table.clone(players)
	random:Shuffle(order)

	local indexes: { [Player]: number } = {}
	local counts = { 0, 0 }
	for _, player in order do
		local friendCounts = { 0, 0 }
		for _, friend in getFriends(player) do
			local friendIndex = indexes[friend]
			if friendIndex then
				friendCounts[friendIndex] += 1
			end
		end

		local index = TeamAssigner.chooseTeam(counts, friendCounts)
		if index then
			indexes[player] = index
			counts[index] += 1
		end
	end

	return indexes
end

return table.freeze(TeamAssigner)
