--!strict
-- Comunicação com o Roblox sobre os Game Passes do loadout: preço, janela de compra e a posse
-- que o server publica. Só serve para a tela: quem libera o item é o server.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UnlockConfig = require(ReplicatedStorage.Shared.UnlockConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)

type OwnershipCallback = (itemId: string, wasRequested: boolean) -> ()

local player = Players.LocalPlayer

local prices: { [string]: number } = {}
local pendingPrices: { [string]: boolean } = {}
-- Itens cuja compra foi aberta aqui: ao virarem posse, a tela já os marca
local requestedItems: { [string]: boolean } = {}
local priceLoadedCallbacks: { () -> () } = {}

local LoadoutPassServiceClient = {}

function LoadoutPassServiceClient.isOwned(itemId: string): boolean
	return player:GetAttribute(UnlockModule.getOwnedAttribute(itemId)) == true
end

-- Sem preço se a consulta falhar ou o passe estiver fora de venda
local function loadPrice(itemId: string, passId: number)
	pendingPrices[itemId] = true
	local isOk, result = pcall(function()
		return MarketplaceService:GetProductInfoAsync(passId, Enum.InfoType.GamePass)
	end)
	pendingPrices[itemId] = nil

	if not isOk then
		warn(`[Loadout] falha ao ler o preço do passe {passId}: {result}`)
		return
	end

	local price = (result :: any).PriceInRobux
	if not (result :: any).IsForSale or not price then
		return
	end

	prices[itemId] = price
	for _, callback in priceLoadedCallbacks do
		callback()
	end
end

-- Não pausa: sem o preço em mãos, devolve nil, busca e avisa pelo onPriceLoaded
function LoadoutPassServiceClient.getPrice(itemId: string): number?
	local passId = UnlockModule.getPassId(itemId)
	if passId and not prices[itemId] and not pendingPrices[itemId] then
		task.spawn(loadPrice, itemId, passId)
	end

	return prices[itemId]
end

function LoadoutPassServiceClient.onPriceLoaded(callback: () -> ())
	table.insert(priceLoadedCallbacks, callback)
end

function LoadoutPassServiceClient.promptPurchase(itemId: string)
	local passId = UnlockModule.getPassId(itemId)
	if not passId then
		return
	end

	requestedItems[itemId] = true
	local isOk, message = pcall(function()
		MarketplaceService:PromptGamePassPurchase(player, passId)
	end)
	if not isOk then
		warn(`[Loadout] falha ao abrir a compra do passe {passId}: {message}`)
	end
end

-- wasRequested: a posse veio de uma compra aberta nesta sessão, e não do carregamento
function LoadoutPassServiceClient.observeOwnership(callback: OwnershipCallback)
	for itemId in UnlockConfig.PassIds do
		local attribute = UnlockModule.getOwnedAttribute(itemId)
		player:GetAttributeChangedSignal(attribute):Connect(function()
			callback(itemId, requestedItems[itemId] == true)
			requestedItems[itemId] = nil
		end)
	end
end

return table.freeze(LoadoutPassServiceClient)
