--!strict
-- Entrada da bandeira: recebe o começo e o fim de cada toque no prompt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagHolds = require(script.Parent.FlagHolds)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local setFlagHeld = events:WaitForChild("SetFlagHeld") :: RemoteEvent

local rateLimiter =
	RateLimiterModule.new(FlagConfig.Server.HoldBurst, FlagConfig.Server.HoldRefillPerSecond)

setFlagHeld.OnServerEvent:Connect(function(player: Player, teamName: unknown, isHeld: unknown)
	if typeof(teamName) ~= "string" or typeof(isHeld) ~= "boolean" then
		return
	end

	-- Soltar não passa pelo limite: descartado, o toque seguiria até completar
	if not isHeld then
		FlagHolds.release(player, teamName)
		return
	end

	if rateLimiter.allow(player) then
		FlagHolds.start(player, teamName)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	rateLimiter.forget(player)
	FlagHolds.forget(player)
end)
RunService.Heartbeat:Connect(FlagHolds.step)
