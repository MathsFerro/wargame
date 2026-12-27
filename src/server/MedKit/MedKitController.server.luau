--!strict
-- Entrada da caixa médica: avisa as curas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitHealer = require(script.Parent.MedKitHealer)

local events = ReplicatedStorage:WaitForChild("Events")
local medKitHealed = events:WaitForChild("MedKitHealed") :: RemoteEvent

MedKitHealer.observeHeal(function(player: Player)
	medKitHealed:FireClient(player)
end)
