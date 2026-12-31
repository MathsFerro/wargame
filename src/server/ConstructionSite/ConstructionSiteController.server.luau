--!strict
-- Entrada do Remote dos hits: valida o argumento, limita o começo, delega ao ConstructionSiteService
-- e avisa os clients das peças concluídas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteService = require(script.Parent.ConstructionSiteService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local setHammering = events:WaitForChild("SetHammering") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

local config = ConstructionSiteConfig.RateLimit
local limiter = RateLimiterModule.new(config.Burst, config.RefillPerSecond)

setHammering.OnServerEvent:Connect(function(player: Player, site: unknown)
	-- Tudo que não é um começo válido vale como parar, inclusive a troca de obra acima do limite. Uma
	-- obra que acabou de sumir também chega como nil
	if typeof(site) ~= "Instance" or not ConstructionSiteModule.isSite(site) then
		ConstructionSiteService.stopHammering(player)
		return
	end
	if not limiter.allow(player) then
		ConstructionSiteService.stopHammering(player)
		return
	end

	ConstructionSiteService.startHammering(player, site :: BasePart)
end)

ConstructionSiteService.observeCompletion(function(_owner, base)
	blockPlaced:FireAllClients(base)
end)

Players.PlayerRemoving:Connect(limiter.forget)
