--!strict
-- Quem joga a partida: um Player ou a identidade replicada de um bot. Igual no server e no client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local BotConfig = require(script.Parent.Parent.BotConfig)
local TeamConfig = require(script.Parent.Parent.TeamConfig)

local ATTRIBUTES = BotConfig.Attributes

-- O ObjectValue do bot guarda o personagem atual; o resto fica nos atributos, inclusive o placar
export type Participant = Player | ObjectValue

local botsFolder = ReplicatedStorage:WaitForChild(BotConfig.FolderName) :: Folder

local ParticipantModule = {}

function ParticipantModule.isBot(participant: Participant): boolean
	return not participant:IsA("Player")
end

function ParticipantModule.getId(participant: Participant): number
	if participant:IsA("Player") then
		return participant.UserId
	end

	return participant:GetAttribute(ATTRIBUTES.Id) :: number
end

function ParticipantModule.getName(participant: Participant): string
	if participant:IsA("Player") then
		return participant.DisplayName
	end

	return participant:GetAttribute(ATTRIBUTES.Name) :: string
end

function ParticipantModule.getTeam(participant: Participant): Team?
	if participant:IsA("Player") then
		return participant.Team
	end

	return Teams:FindFirstChild(participant:GetAttribute(ATTRIBUTES.Team) :: string) :: Team?
end

function ParticipantModule.getCharacter(participant: Participant): Model?
	if participant:IsA("Player") then
		return participant.Character
	end

	return participant.Value :: Model?
end

-- nil no boneco de teste
function ParticipantModule.fromCharacter(character: Model): Participant?
	local player = Players:GetPlayerFromCharacter(character)
	if player then
		return player
	end

	local botId = character:GetAttribute(ATTRIBUTES.Id)

	return if botId then botsFolder:FindFirstChild(tostring(botId)) :: ObjectValue? else nil
end

-- nil se ele já saiu. Os ids dos bots nunca são os de um jogador
function ParticipantModule.fromId(id: number): Participant?
	local player = Players:GetPlayerByUserId(id)
	if player then
		return player
	end

	return botsFolder:FindFirstChild(tostring(id)) :: ObjectValue?
end

function ParticipantModule.hasBotOnTeam(teamName: string): boolean
	for _, bot in botsFolder:GetChildren() do
		if bot:GetAttribute(ATTRIBUTES.Team) == teamName then
			return true
		end
	end

	return false
end

-- Bots não contam: false contra um time só de bots ou vazio
function ParticipantModule.hasPlayerOnEnemyTeam(participant: Participant): boolean
	local ownTeam = ParticipantModule.getTeam(participant)
	for _, settings in TeamConfig.Teams do
		local team = Teams:FindFirstChild(settings.Name) :: Team?
		if team and team ~= ownTeam and #team:GetPlayers() > 0 then
			return true
		end
	end

	return false
end

function ParticipantModule.getBotsFolder(): Folder
	return botsFolder
end

-- Os jogadores e os bots, inclusive os que estão saindo
function ParticipantModule.findAll(): { Participant }
	local participants = botsFolder:GetChildren() :: { any }
	for _, player in Players:GetPlayers() do
		table.insert(participants, player)
	end

	return participants
end

return table.freeze(ParticipantModule)
