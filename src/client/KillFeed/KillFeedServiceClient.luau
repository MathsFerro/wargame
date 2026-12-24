--!strict
-- Recebe do server as eliminações do killfeed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local killFeedEntry = events:WaitForChild("KillFeedEntry") :: RemoteEvent

local KillFeedServiceClient = {}

function KillFeedServiceClient.onEntry(callback: (entry: KillFeedConfig.Entry) -> ())
	killFeedEntry.OnClientEvent:Connect(callback)
end

return table.freeze(KillFeedServiceClient)
