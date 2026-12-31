--!strict
-- Conteúdo da aba da loja na tela de loadout: a área com rolagem, os botões de compra e as
-- animações, que só rodam com a aba visível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)
local ShopAnimations = require(script.Parent.ShopAnimations)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)

local MIN_OVERFLOW = 1 -- em pixels; menos que isso é arredondamento

type State = {
	_list: ScrollingFrame,
	_animations: ShopAnimations.ShopAnimations,
	_offers: { ShopContent.Offer },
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

-- O preço que ainda não chegou é buscado aqui e, ao chegar, redesenha
local function refreshOffers(offers: { ShopContent.Offer })
	for _, offer in offers do
		local price = ProductServiceClient.getSalePrice(offer.productKey)
		offer.buyButton.Visible = price ~= nil
		offer.comingSoon.Visible = price == nil
		if price then
			offer.buyButton.Text = (string.gsub(ShopConfig.Texts.Price, "{price}", tostring(price)))
		end
	end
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
		end),
	}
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
		_offers = content.offers,
		_connections = connections,
	}, ShopPanel)
end

-- A aba apareceu: volta ao topo e repete a entrada
function ShopPanel.show(self: ShopPanel)
	self._list.CanvasPosition = Vector2.zero
	refreshOffers(self._offers)
	self._animations:play()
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
