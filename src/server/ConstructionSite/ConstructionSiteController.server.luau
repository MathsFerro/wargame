--!strict
-- Entrada do Remote dos hits: valida o argumento, limita o começo, delega a obra ao
-- ConstructionSiteService e a construção pronta ao RepairService, e avisa os clients das peças
-- concluídas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteService = require(script.Parent.ConstructionSiteService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)
local RepairService = require(script.Parent.Parent.Repair.RepairService)

local events = ReplicatedStorage:WaitForChild("Events")
local setHammering = events:WaitForChild("SetHammering") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

local config = ConstructionSiteConfig.RateLimit
local limiter = RateLimiterModule.new(config.Burst, config.RefillPerSecond)

local function stop(player: Player)
	ConstructionSiteService.stopHammering(player)
	RepairService.stop(player)
end

setHammering.OnServerEvent:Connect(function(player: Player, target: unknown)
	-- Tudo que não é um começo válido vale como parar, inclusive a troca de alvo acima do limite. O
	-- que acabou de sumir também chega como nil
	if typeof(target) ~= "Instance" then
		stop(player)
		return
	end

	local isSite = ConstructionSiteModule.isSite(target)
	if not isSite and not RepairModule.isConstruction(target) then
		stop(player)
		return
	end
	if not limiter.allow(player) then
		stop(player)
		return
	end

	-- O martelo só bate em um alvo por vez
	if isSite then
		RepairService.stop(player)
		ConstructionSiteService.startHammering(player, target :: BasePart)
		return
	end
	ConstructionSiteService.stopHammering(player)
	RepairService.start(player, target :: BasePart)
end)

ConstructionSiteService.observeCompletion(function(_owner, base)
	blockPlaced:FireAllClients(base)
end)

Players.PlayerRemoving:Connect(limiter.forget)
