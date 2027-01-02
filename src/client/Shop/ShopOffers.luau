--!strict
-- Estado dos pacotes à venda (Developer Products): o botão com o preço ou o "Coming soon", o selo de
-- economia e o saldo. Serve à aba da loja e ao menu de compra da tela de morte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)

local texts = ShopConfig.Texts

-- Textos com {price} e {count}
export type Labels = {
	price: string,
	balance: string,
}

-- Os do menu de compra da tela de morte
local CLASSIC_LABELS: Labels = table.freeze({ price = texts.Price, balance = texts.Balance })

local ShopOffers = {}

function ShopOffers.formatPrice(price: number, template: string): string
	return (string.gsub(template, "{price}", tostring(price)))
end

-- Quanto o pacote sai mais barato que o mesmo tanto comprado no menor, pelos preços do Roblox. Sem um
-- dos preços ou sem economia, não há selo
local function refreshSaving(saving: ShopContent.Saving, productKey: string, price: number?)
	local comparedPrice = ProductServiceClient.getSalePrice(saving.comparedKey)
	local percent = 0
	if price and comparedPrice then
		local quantity = ProductConfig.Products[productKey].SelfRevives
		local comparedQuantity = ProductConfig.Products[saving.comparedKey].SelfRevives
		local fullPrice = comparedPrice * quantity / comparedQuantity
		percent = math.floor((1 - price / fullPrice) * 100)
	end

	local badge = saving.badge
	badge.frame.Visible = percent > 0
	badge.label.Text = (string.gsub(texts.SavingPercent, "{percent}", tostring(percent)))
end

-- Sem dados carregados, não há saldo a mostrar
local function refreshBalance(label: TextLabel, template: string)
	local count = ProductServiceClient.getSelfRevives()
	label.Visible = count ~= nil
	label.Text = (string.gsub(template, "{count}", tostring(count or 0)))
end

-- O preço que ainda não chegou é buscado aqui e, ao chegar, o ProductServiceClient avisa. Sem labels,
-- valem os textos do menu de compra da tela de morte
function ShopOffers.refresh(offers: { ShopContent.Offer }, labels: Labels?)
	local shownLabels = labels or CLASSIC_LABELS
	for _, offer in offers do
		local price = ProductServiceClient.getSalePrice(offer.productKey)
		offer.buyButton.Visible = price ~= nil
		offer.comingSoon.Visible = price == nil
		if price then
			offer.buyButton.Text = ShopOffers.formatPrice(price, shownLabels.price)
		end
		if offer.saving then
			refreshSaving(offer.saving, offer.productKey, price)
		end
		if offer.balance then
			refreshBalance(offer.balance, shownLabels.balance)
		end
	end
end

return table.freeze(ShopOffers)
