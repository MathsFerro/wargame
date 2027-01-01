--!strict
-- Nomes de exibição das contas do ranking, inclusive de quem não está no servidor. Cada conta é
-- consultada no Roblox uma vez, e o resultado fica em memória.

local Players = game:GetService("Players")
local UserService = game:GetService("UserService")

-- false: o Roblox não devolveu a conta, como as banidas
local names: { [number]: string | false } = {}

local LeaderboardNames = {}

-- Guarda o nome de quem está no servidor, que não precisa de consulta
local function rememberPlayer(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		names[userId] = player.DisplayName
	end
end

local function query(userIds: { number }): boolean
	local isOk, result = pcall(function(): any
		return UserService:GetUserInfosByUserIdsAsync(userIds)
	end)
	if not isOk then
		warn(`[Leaderboard] falha ao ler {#userIds} nomes: {result}`)
		return false
	end

	for _, userId in userIds do
		names[userId] = false
	end
	for _, info in result do
		names[info.Id] = info.DisplayName
	end

	return true
end

-- Consulta os nomes que faltam, em um só pedido. Pausa a thread. false se a consulta falhar
function LeaderboardNames.load(userIds: { number }): boolean
	local missing: { number } = {}
	for _, userId in userIds do
		rememberPlayer(userId)
		-- Os negativos são os jogadores do teste local, sem conta no Roblox
		if names[userId] == nil and userId > 0 then
			table.insert(missing, userId)
		end
	end

	return #missing == 0 or query(missing)
end

-- nil se o nome ainda não pôde ser lido; false se a conta não existe mais
function LeaderboardNames.find(userId: number): (string | false)?
	return names[userId]
end

return table.freeze(LeaderboardNames)
