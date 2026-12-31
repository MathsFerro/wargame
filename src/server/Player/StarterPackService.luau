--!strict
-- Entrega o que o Starter Pack dá uma única vez: os Self-revive e o boost de XP. Precisa da posse do
-- passe e da sessão de dados, que chegam em qualquer ordem. A Vector segue só a posse.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local PlayerPremiumItemsService = require(script.Parent.PlayerPremiumItemsService)
local PlayerProductsService = require(script.Parent.PlayerProductsService)
local StarterPackConfig = require(ReplicatedStorage.Shared.StarterPackConfig)

local StarterPackService = {}

-- Pode ser chamada de novo: a marca de entrega, salva junto, impede a repetição
local function tryGrant(player: Player)
	if not PlayerPremiumItemsService.isConfirmed(player, StarterPackConfig.ItemId) then
		return
	end

	local isGranted = DataService.grantStarterPack(
		player.UserId,
		StarterPackConfig.SelfRevives,
		StarterPackConfig.XpBoostSeconds
	)
	if isGranted then
		PlayerProductsService.publishSelfRevives(player)
	end
end

function StarterPackService.init()
	PlayerPremiumItemsService.observeOwnership(function(player, itemId)
		if itemId == StarterPackConfig.ItemId then
			tryGrant(player)
		end
	end)
	DataService.observeSession(function(userId)
		local player = Players:GetPlayerByUserId(userId)
		if player then
			tryGrant(player)
		end
	end)
end

return table.freeze(StarterPackService)
