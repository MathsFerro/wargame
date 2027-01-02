--!strict
-- Som de caixa registradora a cada compra feita no jogo, só para quem comprou. Vale para a loja, o
-- "BUY" do loadout e a compra da tela de morte. Só toca o som: quem entrega é o server.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local player = Players.LocalPlayer

local function playIfPurchased(wasPurchased: boolean)
	if wasPurchased then
		StudioSounds.playPersonal(ShopConfig.PurchaseSoundName)
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(
	function(buyer: Player, _passId: number, wasPurchased: boolean)
		if buyer == player then
			playIfPurchased(wasPurchased)
		end
	end
)
MarketplaceService.PromptProductPurchaseFinished:Connect(
	function(userId: number, _productId: number, wasPurchased: boolean)
		if userId == player.UserId then
			playIfPurchased(wasPurchased)
		end
	end
)
