--!strict
-- Descobre quais jogadores do servidor são amigos de quem está entrando.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

-- Guardado nos dois sentidos: quem entrou depois já pode ter a resposta quando a consulta do
-- primeiro, que nem chegou a vê-lo, ainda não terminou
local knownFriends: { [Player]: { [Player]: true } } = {}

local FriendQuery = {}

local function remember(player: Player, friend: Player)
	local friends = knownFriends[player] or {}
	friends[friend] = true
	knownFriends[player] = friends
end

-- Pausa a thread. Consulta que falha ou passa do tempo limite conta como "não é amigo"
function FriendQuery.query(player: Player)
	local pendingCount = 0

	for _, other in Players:GetPlayers() do
		if other == player then
			continue
		end

		pendingCount += 1
		task.spawn(function()
			local isOk, result = pcall(player.IsFriendsWithAsync, player, other.UserId)
			pendingCount -= 1

			if not isOk then
				warn(`[Team] falha ao consultar amizade: {result}`)
			elseif result and player.Parent == Players and other.Parent == Players then
				remember(player, other)
				remember(other, player)
			end
		end)
	end

	local deadline = os.clock() + TeamConfig.FriendQueryTimeout
	while pendingCount > 0 and os.clock() < deadline do
		task.wait()
	end
end

-- Inclui o que as consultas dos outros jogadores já descobriram sobre este
function FriendQuery.getFriends(player: Player): { Player }
	local friends: { Player } = {}

	for friend in knownFriends[player] or {} do
		table.insert(friends, friend)
	end

	return friends
end

function FriendQuery.forget(player: Player)
	knownFriends[player] = nil

	for _, friends in knownFriends do
		friends[player] = nil
	end
end

return table.freeze(FriendQuery)
