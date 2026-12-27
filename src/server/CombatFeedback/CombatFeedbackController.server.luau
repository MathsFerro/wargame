--!strict
-- Envia os avisos de cada acerto e assistência aos clients. Os Remotes são só de ida: nada vem do
-- client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.CombatFeedbackService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local events = ReplicatedStorage:WaitForChild("Events")
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local assistConfirmed = events:WaitForChild("AssistConfirmed") :: RemoteEvent
local damageTaken = events:WaitForChild("DamageTaken") :: RemoteEvent

-- Boneco de teste não é jogador: vale o nome do modelo
local function findVictimName(target: Model): string
	local victim = Players:GetPlayerFromCharacter(target)
	return if victim then victim.DisplayName else target.Name
end

CombatFeedbackService.setObserver({
	onHitConfirmed = function(attacker, hit)
		hitConfirmed:FireClient(attacker, hit)
		if hit.IsElimination then
			local victimName = findVictimName(hit.Target)
			eliminationConfirmed:FireClient(attacker, victimName, hit.IsHeadshot)
		end
	end,
	onDamageTaken = function(victim, report)
		damageTaken:FireClient(victim, report.Attacker, report.Damage, report.AttackerPosition)
	end,
})

StatsService.observeAssists(function(assister, victim)
	assistConfirmed:FireClient(assister, victim.DisplayName)
end)
