--!strict
-- Entrada da Caixa de Shields: recebe o pedido de uso e avisa quem recebeu o escudo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local ShieldBoxService = require(script.Parent.ShieldBoxService)

local events = ReplicatedStorage:WaitForChild("Events")
local useShieldBox = events:WaitForChild("UseShieldBox") :: RemoteEvent
local shieldReceived = events:WaitForChild("ShieldReceived") :: RemoteEvent

-- Sem rajada: dois pedidos colados do mesmo jogador não viram dois usos
local rateLimiter = RateLimiterModule.new(1, 1 / ShieldBoxConfig.Server.MinUseInterval)

useShieldBox.OnServerEvent:Connect(function(player: Player, model: unknown)
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return
	end

	if not rateLimiter.allow(player) then
		return
	end

	local response = ShieldBoxService.use(player, model)
	if response.Success then
		shieldReceived:FireClient(player)
	end
end)

Players.PlayerRemoving:Connect(rateLimiter.forget)
