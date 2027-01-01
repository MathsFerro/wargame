--!strict
-- Entrada do Self-revive: o pedido traz, no máximo, o pacote que o jogador quer comprar, e quem
-- decide é o ReviveService. Também recebe o abrir e fechar do menu de compra e avisa ao comprador
-- que a compra ficou no saldo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveService = require(script.Parent.ReviveService)

local events = ReplicatedStorage:WaitForChild("Events")
local revive = events:WaitForChild("Revive") :: RemoteFunction
local selfReviveSaved = events:WaitForChild("SelfReviveSaved") :: RemoteEvent
local reviveMenu = events:WaitForChild("ReviveMenu") :: RemoteEvent

local rateLimiter = RateLimiterModule.new(1, 1 / ReviveConfig.RequestCooldown)
local menuRateLimiter = RateLimiterModule.new(2, 1 / ReviveConfig.MenuOpenCooldown)

revive.OnServerInvoke = function(player: Player, productKey: unknown): ReviveService.Response
	if not rateLimiter.allow(player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	-- O service confere se o pacote é um dos vendidos na tela de morte
	local chosenKey = if typeof(productKey) == "string" then productKey else nil

	return ReviveService.request(player, chosenKey)
end

-- O menu de compra abriu ou fechou. O de fechado não passa pelo limite: perdido, deixaria o respawn
-- parado até o fim do prazo
reviveMenu.OnServerEvent:Connect(function(player: Player, isOpen: unknown)
	if typeof(isOpen) ~= "boolean" then
		return
	end

	if not isOpen then
		ReviveService.closeMenu(player)
		return
	end

	if menuRateLimiter.allow(player) then
		ReviveService.openMenu(player)
	end
end)

ReviveService.observeSavedPurchase(function(player)
	selfReviveSaved:FireClient(player)
end)

Players.PlayerRemoving:Connect(rateLimiter.forget)
Players.PlayerRemoving:Connect(menuRateLimiter.forget)
