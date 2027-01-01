--!strict
-- Recebe do server o dano levado. O client não envia nada por aqui. A confirmação dos próprios
-- acertos chega pelo WeaponServiceClient.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

local events = ReplicatedStorage:WaitForChild("Events")
local damageTaken = events:WaitForChild("DamageTaken") :: RemoteEvent

local CombatFeedbackServiceClient = {}

function CombatFeedbackServiceClient.onDamageTaken(callback: (
	attacker: ParticipantModule.Participant?,
	damage: number,
	attackerPosition: Vector3?
) -> ())
	damageTaken.OnClientEvent:Connect(callback)
end

return table.freeze(CombatFeedbackServiceClient)
