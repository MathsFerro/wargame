--!strict
-- A que distância os jogadores estão de um bot: perto deles, nenhum pode sumir.

local Players = game:GetService("Players")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)

local BotProximity = {}

-- Até o jogador vivo mais próximo, de qualquer time. Infinita sem nenhum
function BotProximity.getPlayerDistance(position: Vector3): number
	local nearest = math.huge
	for _, player in Players:GetPlayers() do
		local _, head = CharacterModule.findAlive(player)
		if head then
			nearest = math.min(nearest, (head.Position - position).Magnitude)
		end
	end

	return nearest
end

-- Se há um jogador vivo do time até essa distância
function BotProximity.isPlayerNear(position: Vector3, teamName: string, distance: number): boolean
	for _, player in Players:GetPlayers() do
		local _, head = CharacterModule.findAlive(player)
		local isTeammate = player.Team ~= nil and player.Team.Name == teamName
		if isTeammate and head and (head.Position - position).Magnitude <= distance then
			return true
		end
	end

	return false
end

return table.freeze(BotProximity)
