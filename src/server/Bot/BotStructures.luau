--!strict
-- O que os bots de cada time têm no mapa, obras e peças prontas: o teto do time e o espaço entre uma
-- construção e outra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotBuildConfig = require(ReplicatedStorage.Shared.BotBuildConfig)

local structures: { [string]: { [BasePart]: true } } = {}

local BotStructures = {}

local function getTeam(teamName: string): { [BasePart]: true }
	local team = structures[teamName]
	if not team then
		team = {}
		structures[teamName] = team
	end

	return team
end

-- Sai sozinha quando é destruída, inclusive a obra que vira peça e tudo o que o fim da partida limpa
function BotStructures.add(teamName: string, part: BasePart)
	local team = getTeam(teamName)
	team[part] = true
	part.Destroying:Once(function()
		team[part] = nil
	end)
end

-- Se o time ainda pode ter mais count peças, e se não há outra dele perto do ponto
function BotStructures.hasRoom(teamName: string, point: Vector3, count: number): boolean
	local total = 0
	for part in getTeam(teamName) do
		total += 1
		if (part.Position - point).Magnitude < BotBuildConfig.MinSpacing then
			return false
		end
	end

	return total + count <= BotBuildConfig.MaxPerTeam
end

return table.freeze(BotStructures)
