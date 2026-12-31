--!strict
-- Entrada do Self-revive: o pedido não tem argumentos, e quem decide é o ReviveService. Também avisa
-- ao comprador que a compra ficou no saldo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveService = require(script.Parent.ReviveService)

local events = ReplicatedStorage:WaitForChild("Events")
local revive = events:WaitForChild("Revive") :: RemoteFunction
local selfReviveSaved = events:WaitForChild("SelfReviveSaved") :: RemoteEvent

local rateLimiter = RateLimiterModule.new(1, 1 / ReviveConfig.RequestCooldown)

revive.OnServerInvoke = function(player: Player): ReviveService.Response
	if not rateLimiter.allow(player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	return ReviveService.request(player)
end

ReviveService.observeSavedPurchase(function(player)
	selfReviveSaved:FireClient(player)
end)

Players.PlayerRemoving:Connect(rateLimiter.forget)
