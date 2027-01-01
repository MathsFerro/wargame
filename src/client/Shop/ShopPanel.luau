--!strict
-- Conteúdo da aba da loja na tela de loadout: a área com rolagem, os botões de compra e as
-- animações, que só rodam com a aba visível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DirtCapacityOffer = require(script.Parent.DirtCapacityOffer)
local LoadoutPassServiceClient = require(script.Parent.Parent.Loadout.LoadoutPassServiceClient)
local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)
local ShopAnimations = require(script.Parent.ShopAnimations)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local StarterPackConfig = require(ReplicatedStorage.Shared.StarterPackConfig)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

local MIN_OVERFLOW = 1 -- em pixels; menos que isso é arredondamento

type State = {
	_list: ScrollingFrame,
	_animations: ShopAnimations.ShopAnimations,
	_content: ShopContent.Content,
	_connections: { RBXScriptConnection },
}

local ShopPanel = {}
ShopPanel.__index = ShopPanel

export type ShopPanel = typeof(setmetatable({} :: State, ShopPanel))

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "Content"
	list.Size = UDim2.fromScale(1, 1)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	-- O mínimo é a própria área, para o conteúdo ficar no meio dela em telas altas
	list.CanvasSize = UDim2.fromScale(0, 1)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Selectable = false
	list.Parent = parent

	return list
end

local function createHolder(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Blocks"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(0, ShopContent.getHeight())
	constraint.Parent = holder

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, ShopConfig.ContentGap)
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = holder

	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, ShopConfig.ContentPadding)
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.Parent = holder

	return holder
end

-- O ScrollingFrame não tira a barra da largura dos blocos, e a mostra por frações de pixel
local function fitScrollBar(list: ScrollingFrame, holder: Frame)
	local overflow = list.AbsoluteCanvasSize.Y - list.AbsoluteSize.Y
	local canScroll = overflow > MIN_OVERFLOW
	local reserved = if canScroll
		then ShopConfig.ScrollBarThickness + ShopConfig.ScrollBarGap
		else 0

	list.ScrollingEnabled = canScroll
	list.ScrollBarThickness = if canScroll then ShopConfig.ScrollBarThickness else 0
	-- Mesmo com espessura 0, o Roblox ainda desenha um risco de 1 px
	list.ScrollBarImageTransparency = if canScroll then 0 else 1
	holder.Size = UDim2.new(1, -reserved, 1, 0)
end

local function formatPrice(price: number): string
	return (string.gsub(ShopConfig.Texts.Price, "{price}", tostring(price)))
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

	saving.badge.Visible = percent > 0
	saving.label.Text = (string.gsub(ShopConfig.Texts.Saving, "{percent}", tostring(percent)))
end

-- O preço que ainda não chegou é buscado aqui e, ao chegar, redesenha
local function refreshOffers(offers: { ShopContent.Offer })
	for _, offer in offers do
		local price = ProductServiceClient.getSalePrice(offer.productKey)
		offer.buyButton.Visible = price ~= nil
		offer.comingSoon.Visible = price == nil
		if price then
			offer.buyButton.Text = formatPrice(price)
		end
		if offer.saving then
			refreshSaving(offer.saving, offer.productKey, price)
		end
	end
end

-- Comprado, à venda ou, sem passe ou preço, "Coming soon". passKey nil: não há mais o que comprar
local function refreshPassButtons(buttons: ShopContent.PassButtons, passKey: string?)
	local price = if passKey then LoadoutPassServiceClient.getPrice(passKey) else nil
	buttons.owned.Visible = passKey == nil
	buttons.buyButton.Visible = price ~= nil
	buttons.comingSoon.Visible = passKey ~= nil and price == nil
	if price then
		buttons.buyButton.Text = formatPrice(price)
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
	local list = createList(parent)
	local holder = createHolder(list)
	local content = ShopContent.create(holder)
	local function fit()
		fitScrollBar(list, holder)
	end
	fit()
	local animations = ShopAnimations.new(content)
	local connections = {
		list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(fit),
		list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit),
		SettingsState.onChanged(function(name)
			if name == "GraphicsQuality" then
				animations:refreshQuality()
			end
		end),
		ProductServiceClient.onChanged(function()
			refreshOffers(content.offers)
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
		_list = list,
		_animations = animations,
		_content = content,
		_connections = connections,
	}, ShopPanel)
end

-- A aba apareceu: volta ao topo e repete a entrada
function ShopPanel.show(self: ShopPanel)
	self._list.CanvasPosition = Vector2.zero
	refreshOffers(self._content.offers)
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
	self._list:Destroy()
end

return ShopPanel
