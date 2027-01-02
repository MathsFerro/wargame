--!strict
-- Envia os avisos de cada acerto e assistência aos clients. Os Remotes são só de ida: nada vem do
-- client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.CombatFeedbackService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local events = ReplicatedStorage:WaitForChild("Events")
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local assistConfirmed = events:WaitForChild("AssistConfirmed") :: RemoteEvent
local damageTaken = events:WaitForChild("DamageTaken") :: RemoteEvent

-- Boneco de teste não é participante: vale o nome do modelo, e a recompensa é a de um jogador
local function notifyElimination(attacker: Player, target: Model, isHeadshot: boolean)
	local victim = ParticipantModule.fromCharacter(target)
	local name = if victim then ParticipantModule.getName(victim) else target.Name
	local isBot = victim ~= nil and ParticipantModule.isBot(victim)
	eliminationConfirmed:FireClient(attacker, name, isHeadshot, isBot)
end

CombatFeedbackService.setObserver({
	onElimination = notifyElimination,
	onHitConfirmed = function(attacker, hit)
		hitConfirmed:FireClient(attacker, hit)
		if hit.IsElimination then
			notifyElimination(attacker, hit.Target, hit.IsHeadshot)
		end
	end,
	onDamageTaken = function(victim, report)
		damageTaken:FireClient(victim, report.Attacker, report.Damage, report.AttackerPosition)
	end,
})

StatsService.observeAssists(function(assister, victim, damageShare)
	if assister:IsA("Player") then
		assistConfirmed:FireClient(
			assister,
			ParticipantModule.getName(victim),
			ParticipantModule.isBot(victim),
			ScoreService.getAssistPoints(damageShare)
		)
	end
end)
