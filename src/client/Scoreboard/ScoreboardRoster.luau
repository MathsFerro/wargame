--!strict
-- Lê quem está em cada time e os números que o server publicou, já na ordem de exibição.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local ATTRIBUTES = ScoreConfig.Attributes

export type Entry = {
	userId: number,
	name: string,
	level: number?, -- nil sem sessão de dados
	score: number,
	kills: number,
	assists: number,
	deaths: number,
	isLocal: boolean,
}

export type TeamColumn = { title: string, color: Color3, entries: { Entry } }

local localPlayer = Players.LocalPlayer

local ScoreboardRoster = {}

local function readNumber(player: Player, attribute: string): number
	return player:GetAttribute(attribute) :: number? or 0
end

local function createEntry(player: Player): Entry
	return {
		userId = player.UserId,
		name = player.DisplayName,
		level = player:GetAttribute(ProgressionConfig.Attributes.Level) :: number?,
		score = readNumber(player, ATTRIBUTES.Score),
		kills = readNumber(player, ATTRIBUTES.Kills),
		assists = readNumber(player, ATTRIBUTES.Assists),
		deaths = readNumber(player, ATTRIBUTES.Deaths),
		isLocal = player == localPlayer,
	}
end

local function ranksAbove(first: Entry, second: Entry): boolean
	if first.score ~= second.score then
		return first.score > second.score
	end
	if first.kills ~= second.kills then
		return first.kills > second.kills
	end
	if first.deaths ~= second.deaths then
		return first.deaths < second.deaths
	end

	if first.name ~= second.name then
		return first.name < second.name
	end

	-- DisplayName pode repetir, e a ordem não pode trocar a cada atualização
	return first.userId < second.userId
end

local function readTeam(name: string, color: Color3): TeamColumn
	local entries = {}
	for _, player in Players:GetPlayers() do
		if player.Team and player.Team.Name == name then
			table.insert(entries, createEntry(player))
		end
	end
	table.sort(entries, ranksAbove)

	return { title = string.upper(name), color = color, entries = entries }
end

-- O time do próprio jogador vem primeiro; sem time, vale a ordem do TeamConfig
function ScoreboardRoster.read(): { TeamColumn }
	local ownName = if localPlayer.Team then localPlayer.Team.Name else nil
	local teams: { TeamColumn } = {}

	for _, settings in TeamConfig.Teams do
		local position = if settings.Name == ownName then 1 else #teams + 1
		table.insert(teams, position, readTeam(settings.Name, settings.HighlightColor))
	end

	return teams
end

-- Avisa a cada entrada, saída, troca de time ou mudança de número, até a função devolvida rodar.
-- Mudanças do mesmo instante, como os vários atributos de um ganho, viram um aviso só
function ScoreboardRoster.observe(onChanged: () -> ()): () -> ()
	local playerConnections: { [Instance]: { RBXScriptConnection } } = {}
	local pendingNotice: thread? = nil

	local function scheduleNotice()
		if pendingNotice then
			return
		end

		pendingNotice = task.defer(function()
			pendingNotice = nil
			onChanged()
		end)
	end

	local function watch(child: Instance)
		if child:IsA("Player") then
			playerConnections[child] = {
				child:GetPropertyChangedSignal("Team"):Connect(scheduleNotice),
				child.AttributeChanged:Connect(scheduleNotice),
			}
		end
	end

	local function unwatch(child: Instance)
		for _, connection in playerConnections[child] or {} do
			connection:Disconnect()
		end
		playerConnections[child] = nil
	end

	-- ChildRemoved, e não PlayerRemoving: quem saiu já não aparece na leitura
	local listConnections = {
		Players.ChildAdded:Connect(function(child)
			watch(child)
			scheduleNotice()
		end),
		Players.ChildRemoved:Connect(function(child)
			unwatch(child)
			scheduleNotice()
		end),
	}

	for _, player in Players:GetPlayers() do
		watch(player)
	end

	return function()
		if pendingNotice then
			task.cancel(pendingNotice)
			pendingNotice = nil
		end
		for _, connection in listConnections do
			connection:Disconnect()
		end
		for player in table.clone(playerConnections) do
			unwatch(player)
		end
	end
end

return table.freeze(ScoreboardRoster)
