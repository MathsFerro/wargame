--!strict
-- Envia os avisos de cada acerto e assistência aos clients. Os Remotes são só de ida: nada vem do
-- client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.CombatFeedbackService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local events = ReplicatedStorage:WaitForChild("Events")
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local assistConfirmed = events:WaitForChild("AssistConfirmed") :: RemoteEvent
local damageTaken = events:WaitForChild("DamageTaken") :: RemoteEvent

-- Boneco de teste não é participante: vale o nome do modelo
local function findVictimName(target: Model): string
	local victim = ParticipantModule.fromCharacter(target)
	return if victim then ParticipantModule.getName(victim) else target.Name
end

local function notifyElimination(attacker: Player, target: Model, isHeadshot: boolean)
	eliminationConfirmed:FireClient(attacker, findVictimName(target), isHeadshot)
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

StatsService.observeAssists(function(assister, victim)
	if assister:IsA("Player") then
		assistConfirmed:FireClient(assister, ParticipantModule.getName(victim))
	end
end)
