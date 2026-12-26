--!strict
-- Envia os avisos de cada acerto aos clients. Os Remotes são só de ida: nada vem do client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.CombatFeedbackService)

local events = ReplicatedStorage:WaitForChild("Events")
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local damageTaken = events:WaitForChild("DamageTaken") :: RemoteEvent

CombatFeedbackService.setObserver({
	onHitConfirmed = function(attacker, hit)
		hitConfirmed:FireClient(attacker, hit)
		if hit.IsElimination then
			eliminationConfirmed:FireClient(attacker)
		end
	end,
	onDamageTaken = function(victim, report)
		damageTaken:FireClient(victim, report.Attacker, report.Damage, report.AttackerPosition)
	end,
})
