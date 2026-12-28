--!strict
-- Entrada das armas no chão: recebe o pedido de pegar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local DroppedWeaponService = require(script.Parent.DroppedWeaponService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local pickUpWeapon = events:WaitForChild("PickUpWeapon") :: RemoteEvent

local rateLimiter = RateLimiterModule.new(1, 1 / DroppedWeaponConfig.Server.MinRequestInterval)

pickUpWeapon.OnServerEvent:Connect(function(player: Player, part: unknown)
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") then
		return
	end

	if not rateLimiter.allow(player) then
		return
	end

	DroppedWeaponService.pickUp(player, part)
end)

Players.PlayerRemoving:Connect(rateLimiter.forget)
