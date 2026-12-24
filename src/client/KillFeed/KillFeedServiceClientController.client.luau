--!strict
-- Entrada do killfeed no client: entrega cada eliminação recebida à UI.

local Players = game:GetService("Players")

local KillFeedHud = require(script.Parent.KillFeedHud)
local KillFeedServiceClient = require(script.Parent.KillFeedServiceClient)

local hud = KillFeedHud.new(Players.LocalPlayer:WaitForChild("PlayerGui"))

KillFeedServiceClient.onEntry(function(entry)
	hud:add(entry)
end)
