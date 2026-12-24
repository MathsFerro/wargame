--!strict
-- Envia as eliminações a todos os clients. O Remote é só de ida: nada vem do client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedService = require(script.Parent.KillFeedService)

local events = ReplicatedStorage:WaitForChild("Events")
local killFeedEntry = events:WaitForChild("KillFeedEntry") :: RemoteEvent

KillFeedService.observeKills(function(entry)
	killFeedEntry:FireAllClients(entry)
end)
