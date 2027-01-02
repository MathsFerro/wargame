--!strict
-- Aba da loja na tela de loadout: o mosaico fixo, o estado dos botões de compra (preço lido do
-- Roblox, "Coming soon" ou "Owned") e as animações, que só rodam com a aba visível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DirtCapacityOffer = require(script.Parent.DirtCapacityOffer)
local LoadoutPassServiceClient = require(script.Parent.Parent.Loadout.LoadoutPassServiceClient)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)
local ShopAnimations = require(script.Parent.ShopAnimations)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopMosaic = require(script.Parent.ShopMosaic)
local ShopOffers = require(script.Parent.ShopOffers)
local StarterPackConfig = require(ReplicatedStorage.Shared.StarterPackConfig)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

local texts = ShopConfig.Texts

-- Os textos curtos dos blocos da aba
local OFFER_LABELS: ShopOffers.Labels =
	table.freeze({ price = texts.MosaicPrice, balance = texts.MosaicBalance })

type State = {
	_animations: ShopAnimations.ShopAnimations,
	_content: ShopMosaic.Content,
	_connections: { RBXScriptConnection },
}

local ShopPanel = {}
ShopPanel.__index = ShopPanel

export type ShopPanel = typeof(setmetatable({} :: State, ShopPanel))

-- Comprado, à venda ou, sem passe ou preço, "Coming soon". passKey nil: não há mais o que comprar
local function refreshPassButtons(buttons: ShopContent.PassButtons, passKey: string?)
	local price = if passKey then LoadoutPassServiceClient.getPrice(passKey) else nil
	buttons.owned.Visible = passKey == nil
	buttons.buyButton.Visible = price ~= nil
	buttons.comingSoon.Visible = passKey ~= nil and price == nil
	if price then
		buttons.buyButton.Text = ShopOffers.formatPrice(price, texts.MosaicPrice)
	end
end

-- Para os passes de compra única, sem próximo nível
local function refreshSinglePass(buttons: ShopContent.PassButtons, passKey: string)
	local isOwned = LoadoutPassServiceClient.isOwned(passKey)
	refreshPassButtons(buttons, if isOwned then nil else passKey)
end

-- Quanto o Starter Pack sai mais barato que os Self-revive e o 2x XP dele comprados separados. Conta
-- só um 2x XP, menor que o do pacote, e deixa a Vector de fora: a economia real nunca é menor que a
-- mostrada. Sem um dos preços, sem economia ou já comprado, não há selo nem preço riscado
local function refreshStarterPackSaving(content: ShopMosaic.Content)
	local price = LoadoutPassServiceClient.getPrice(StarterPackConfig.ItemId)
	local revivePrice = ProductServiceClient.getSalePrice(ShopConfig.SelfReviveOffers[1].ProductKey)
	local boostPrice = ProductServiceClient.getSalePrice(ShopConfig.BoostProductKey)
	local percent = 0
	local separatePrice = 0
	if price and revivePrice and boostPrice then
		separatePrice = revivePrice * StarterPackConfig.SelfRevives + boostPrice
		percent = math.floor((1 - price / separatePrice) * 100)
	end

	local isOwned = LoadoutPassServiceClient.isOwned(StarterPackConfig.ItemId)
	local hasSaving = percent > 0 and not isOwned
	local badge = content.starterPackBadge
	badge.frame.Visible = hasSaving
	badge.label.Text = (string.gsub(texts.Saving, "{percent}", tostring(percent)))
	content.starterPackSeparatePrice.Visible = hasSaving
	content.starterPackSeparatePrice.Text =
		ShopOffers.formatPrice(separatePrice, texts.SeparatePrice)
end

local function refreshPassCards(content: ShopMosaic.Content)
	refreshSinglePass(content.vip, VipConfig.ItemId)
	refreshSinglePass(content.starterPack, StarterPackConfig.ItemId)
	refreshSinglePass(content.doubleDirt, BlockPlacementConfig.DoubleDirtPass)
	content.vipBadge.frame.Visible = not LoadoutPassServiceClient.isOwned(VipConfig.ItemId)
	refreshStarterPackSaving(content)

	local dirtCapacity = content.dirtCapacity
	local offer = DirtCapacityOffer.read()
	dirtCapacity.detail.Text = offer.detail
	refreshPassButtons(dirtCapacity.buttons, offer.passKey)
end

-- O mosaico enche o parent, a área da aba
function ShopPanel.new(parent: Instance): ShopPanel
	local content = ShopMosaic.create(parent)
	local animations = ShopAnimations.new(content.animated)
	local connections = {
		SettingsState.onChanged(function(name)
			if name == "GraphicsQuality" then
				animations:refreshQuality()
			end
		end),
		ProductServiceClient.onChanged(function()
			ShopOffers.refresh(content.offers, OFFER_LABELS)
			refreshStarterPackSaving(content)
		end),
	}
	table.insert(
		connections,
		content.starterPack.buyButton.Activated:Connect(function()
			LoadoutPassServiceClient.promptPurchase(StarterPackConfig.ItemId)
		end)
	)
	table.insert(
		connections,
		content.dirtCapacity.buttons.buyButton.Activated:Connect(function()
			local passKey = DirtCapacityOffer.read().passKey
			if passKey then
				LoadoutPassServiceClient.promptPurchase(passKey)
			end
		end)
	)
	table.insert(
		connections,
		content.vip.buyButton.Activated:Connect(function()
			LoadoutPassServiceClient.promptPurchase(VipConfig.ItemId)
		end)
	)
	table.insert(
		connections,
		content.doubleDirt.buyButton.Activated:Connect(function()
			LoadoutPassServiceClient.promptPurchase(BlockPlacementConfig.DoubleDirtPass)
		end)
	)
	for _, offer in content.offers do
		table.insert(
			connections,
			offer.buyButton.Activated:Connect(function()
				ProductServiceClient.promptPurchase(offer.productKey)
			end)
		)
	end

	return setmetatable({
		_animations = animations,
		_content = content,
		_connections = connections,
	}, ShopPanel)
end

-- A aba apareceu: atualiza os blocos e repete a entrada
function ShopPanel.show(self: ShopPanel)
	ShopOffers.refresh(self._content.offers, OFFER_LABELS)
	refreshPassCards(self._content)
	self._animations:play()
end

-- Chegou a posse ou o preço de um passe
function ShopPanel.refreshPasses(self: ShopPanel)
	refreshPassCards(self._content)
end

function ShopPanel.hide(self: ShopPanel)
	self._animations:stop()
end

function ShopPanel.Destroy(self: ShopPanel)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._animations:Destroy()
end

return ShopPanel
