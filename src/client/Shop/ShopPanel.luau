--!strict
-- Conteúdo da aba da loja na tela de loadout: os botões de compra e as animações, que só rodam com
-- a aba visível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DirtCapacityOffer = require(script.Parent.DirtCapacityOffer)
local LoadoutPassServiceClient = require(script.Parent.Parent.Loadout.LoadoutPassServiceClient)
local LoadoutScrollArea = require(script.Parent.Parent.Loadout.LoadoutScrollArea)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)
local ShopAnimations = require(script.Parent.ShopAnimations)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopOffers = require(script.Parent.ShopOffers)
local StarterPackConfig = require(ReplicatedStorage.Shared.StarterPackConfig)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

type State = {
	_scrollArea: LoadoutScrollArea.LoadoutScrollArea,
	_animations: ShopAnimations.ShopAnimations,
	_content: ShopContent.Content,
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
		buttons.buyButton.Text = ShopOffers.formatPrice(price)
	end
end

-- Para os passes de compra única, sem próximo nível
local function refreshSinglePass(buttons: ShopContent.PassButtons, passKey: string)
	local isOwned = LoadoutPassServiceClient.isOwned(passKey)
	refreshPassButtons(buttons, if isOwned then nil else passKey)
end

-- Quanto o Starter Pack sai mais barato que os Self-revive e o 2x XP dele comprados separados. Conta
-- só um 2x XP, menor que o do pacote, e deixa a Vector de fora: a economia real nunca é menor que a
-- mostrada. Sem um dos preços, sem economia ou já comprado, não há selo
local function refreshStarterPackBadge(badge: ShopContent.Badge)
	local price = LoadoutPassServiceClient.getPrice(StarterPackConfig.ItemId)
	local revivePrice = ProductServiceClient.getSalePrice(ShopConfig.SelfReviveOffers[1].ProductKey)
	local boostPrice = ProductServiceClient.getSalePrice(ShopConfig.BoostProductKey)
	local percent = 0
	if price and revivePrice and boostPrice then
		local separatePrice = revivePrice * StarterPackConfig.SelfRevives + boostPrice
		percent = math.floor((1 - price / separatePrice) * 100)
	end

	local isOwned = LoadoutPassServiceClient.isOwned(StarterPackConfig.ItemId)
	badge.frame.Visible = percent > 0 and not isOwned
	badge.label.Text = (string.gsub(ShopConfig.Texts.Saving, "{percent}", tostring(percent)))
end

local function refreshPassCards(content: ShopContent.Content)
	refreshSinglePass(content.vip, VipConfig.ItemId)
	refreshSinglePass(content.starterPack, StarterPackConfig.ItemId)
	refreshSinglePass(content.doubleDirt, BlockPlacementConfig.DoubleDirtPass)
	content.vipBadge.frame.Visible = not LoadoutPassServiceClient.isOwned(VipConfig.ItemId)
	refreshStarterPackBadge(content.starterPackBadge)

	local dirtCapacity = content.dirtCapacity
	local offer = DirtCapacityOffer.read()
	dirtCapacity.title.Text = offer.title
	dirtCapacity.detail.Text = offer.detail
	refreshPassButtons(dirtCapacity.buttons, offer.passKey)
end

function ShopPanel.new(parent: Instance): ShopPanel
	local scrollArea = LoadoutScrollArea.new(parent, {
		minHeight = ShopContent.getHeight(),
		gap = ShopConfig.ContentGap,
		padding = ShopConfig.ContentPadding,
		verticalAlignment = Enum.VerticalAlignment.Center,
	})
	local content = ShopContent.create(scrollArea:getHolder())
	local animations = ShopAnimations.new({
		blocks = content.blocks,
		icons = content.icons,
		badges = content.badges,
		shines = content.shines,
		glowBorder = content.vipBorder,
	})
	local connections = {
		SettingsState.onChanged(function(name)
			if name == "GraphicsQuality" then
				animations:refreshQuality()
			end
		end),
		ProductServiceClient.onChanged(function()
			ShopOffers.refresh(content.offers)
			refreshStarterPackBadge(content.starterPackBadge)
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
		_scrollArea = scrollArea,
		_animations = animations,
		_content = content,
		_connections = connections,
	}, ShopPanel)
end

-- A aba apareceu: volta ao topo e repete a entrada
function ShopPanel.show(self: ShopPanel)
	self._scrollArea:scrollToTop()
	ShopOffers.refresh(self._content.offers)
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
	self._scrollArea:Destroy()
end

return ShopPanel
