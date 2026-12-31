--!strict
-- Comunicação com o Roblox sobre os Developer Products: preço, janela de compra e o saldo que o
-- server publica. Só serve para a tela: quem credita e gasta é o server.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)

local player = Players.LocalPlayer

local prices: { [string]: number } = {}
local pendingPrices: { [string]: boolean } = {}
local changed = Instance.new("BindableEvent")

local ProductServiceClient = {}

-- Sem preço se a consulta falhar ou o produto estiver fora de venda
local function loadPrice(productKey: string, productId: number)
	pendingPrices[productKey] = true
	local isOk, result = pcall(function()
		return MarketplaceService:GetProductInfoAsync(productId, Enum.InfoType.Product)
	end)
	pendingPrices[productKey] = nil

	if not isOk then
		warn(`[Product] falha ao ler o preço do produto {productId}: {result}`)
		return
	end

	local price = (result :: any).PriceInRobux
	if not (result :: any).IsForSale or not price then
		return
	end

	prices[productKey] = price
	changed:Fire()
end

-- nil sem dados carregados
function ProductServiceClient.getSelfRevives(): number?
	return player:GetAttribute(ProductConfig.SelfRevivesAttribute) :: number?
end

-- Se o produto pode ser comprado agora, o preço dele. Não pausa: sem o preço em mãos, devolve nil,
-- busca e avisa pelo onChanged. Sem dados carregados, a compra não teria onde entrar
function ProductServiceClient.getSalePrice(productKey: string): number?
	local productId = ProductConfig.Products[productKey].Id
	if productId == ProductConfig.NoProductId or not ProductServiceClient.getSelfRevives() then
		return nil
	end

	if not prices[productKey] and not pendingPrices[productKey] then
		task.spawn(loadPrice, productKey, productId)
	end

	return prices[productKey]
end

function ProductServiceClient.promptPurchase(productKey: string)
	local productId = ProductConfig.Products[productKey].Id
	if productId == ProductConfig.NoProductId then
		return
	end

	local isOk, message = pcall(function()
		MarketplaceService:PromptProductPurchase(player, productId)
	end)
	if not isOk then
		warn(`[Product] falha ao abrir a compra do produto {productId}: {message}`)
	end
end

-- Um preço chegou ou o saldo mudou
function ProductServiceClient.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

player:GetAttributeChangedSignal(ProductConfig.SelfRevivesAttribute):Connect(function()
	changed:Fire()
end)

return table.freeze(ProductServiceClient)
