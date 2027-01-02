--!strict
-- Lê quem está em cada time e os números que o server publicou, já na ordem de exibição.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local VipStatus = require(script.Parent.Parent.Vip.VipStatus)

local ATTRIBUTES = ScoreConfig.Attributes

type Participant = ParticipantModule.Participant

export type Entry = {
	id: number,
	name: string,
	level: number?, -- nil sem sessão de dados
	score: number,
	kills: number,
	assists: number,
	deaths: number,
	isBot: boolean,
	isLocal: boolean,
	isVip: boolean,
}

export type TeamColumn = {
	title: string,
	color: Color3,
	isOwn: boolean,
	entries: { Entry },
}

type TeamSettings = typeof(TeamConfig.Teams[1])

local localPlayer = Players.LocalPlayer

local ScoreboardRoster = {}

local function readNumber(participant: Participant, attribute: string): number
	return participant:GetAttribute(attribute) :: number? or 0
end

local function createEntry(participant: Participant): Entry
	return {
		id = ParticipantModule.getId(participant),
		name = ParticipantModule.getName(participant),
		level = participant:GetAttribute(ProgressionConfig.Attributes.Level) :: number?,
		score = readNumber(participant, ATTRIBUTES.Score),
		kills = readNumber(participant, ATTRIBUTES.Kills),
		assists = readNumber(participant, ATTRIBUTES.Assists),
		deaths = readNumber(participant, ATTRIBUTES.Deaths),
		isBot = ParticipantModule.isBot(participant),
		isLocal = participant == localPlayer,
		isVip = VipStatus.isVip(participant),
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
	return first.id < second.id
end

-- Quem está saindo já deu a linha dele a um jogador
local function isShown(participant: Participant): boolean
	return participant:GetAttribute(BotConfig.Attributes.Leaving) ~= true
end

local function readEntries(teamName: string): { Entry }
	local entries = {}
	for _, participant in ParticipantModule.findAll() do
		local team = ParticipantModule.getTeam(participant)
		if team and team.Name == teamName and isShown(participant) then
			table.insert(entries, createEntry(participant))
		end
	end
	table.sort(entries, ranksAbove)

	return entries
end

local function readTeam(settings: TeamSettings, isOwn: boolean): TeamColumn
	return {
		title = string.upper(settings.Name),
		color = settings.MenuColor,
		isOwn = isOwn,
		entries = readEntries(settings.Name),
	}
end

-- O time do próprio jogador vem primeiro; sem time, vale a ordem do TeamConfig
function ScoreboardRoster.read(): { TeamColumn }
	local ownName = if localPlayer.Team then localPlayer.Team.Name else nil
	local teams: { TeamColumn } = {}

	for _, settings in TeamConfig.Teams do
		local isOwn = settings.Name == ownName
		table.insert(teams, if isOwn then 1 else #teams + 1, readTeam(settings, isOwn))
	end

	return teams
end

-- Avisa a cada entrada, saída, troca de time ou mudança de número, até a função devolvida rodar.
-- Mudanças do mesmo instante, como os vários atributos de um ganho, viram um aviso só
function ScoreboardRoster.observe(onChanged: () -> ()): () -> ()
	local participantConnections: { [Instance]: { RBXScriptConnection } } = {}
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
			participantConnections[child] = {
				child:GetPropertyChangedSignal("Team"):Connect(scheduleNotice),
				child.AttributeChanged:Connect(scheduleNotice),
			}
		elseif child:IsA("ObjectValue") then
			-- O bot não troca de time
			participantConnections[child] = { child.AttributeChanged:Connect(scheduleNotice) }
		end
	end

	local function unwatch(child: Instance)
		for _, connection in participantConnections[child] or {} do
			connection:Disconnect()
		end
		participantConnections[child] = nil
	end

	-- ChildRemoved, e não PlayerRemoving: quem saiu já não aparece na leitura
	local listConnections: { RBXScriptConnection } = {}
	for _, container in { Players, ParticipantModule.getBotsFolder() } :: { Instance } do
		table.insert(
			listConnections,
			container.ChildAdded:Connect(function(child)
				watch(child)
				scheduleNotice()
			end)
		)
		table.insert(
			listConnections,
			container.ChildRemoved:Connect(function(child)
				unwatch(child)
				scheduleNotice()
			end)
		)
	end

	for _, participant in ParticipantModule.findAll() do
		watch(participant)
	end

	return function()
		if pendingNotice then
			task.cancel(pendingNotice)
			pendingNotice = nil
		end
		for _, connection in listConnections do
			connection:Disconnect()
		end
		for participant in table.clone(participantConnections) do
			unwatch(participant)
		end
	end
end

return table.freeze(ScoreboardRoster)
