--!strict
-- Compras de Developer Products: transforma os recibos do Roblox em saldo e publica o saldo em um
-- atributo do Player, só para o client exibir. Os Game Passes ficam no PlayerPremiumItemsService.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)

export type CreditObserver = (
	player: Player,
	productId: number,
	product: ProductConfig.Product
) -> ()

type Receipt = { PlayerId: number, ProductId: number, PurchaseId: string }

local creditObservers: { CreditObserver } = {}

local PlayerProductsService = {}

-- Para quem muda o saldo sem ser uma compra daqui: não avisa os observadores de crédito
function PlayerProductsService.publishSelfRevives(player: Player)
	player:SetAttribute(
		ProductConfig.SelfRevivesAttribute,
		DataService.getSelfRevives(player.UserId)
	)
end

local function notifyCredit(player: Player, product: ProductConfig.Product)
	for _, observer in creditObservers do
		-- Quem observa pode pausar, e a confirmação do recibo não pode esperar por ele
		task.spawn(observer, player, product.Id, product)
	end
end

local function findProduct(productId: number): ProductConfig.Product?
	for _, product in ProductConfig.Products do
		if product.Id == productId then
			return product
		end
	end

	return nil
end

-- Se o recibo já pode ser confirmado: só depois de o ganho e o PurchaseId estarem gravados
local function grantReceipt(receipt: Receipt): boolean
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local product = findProduct(receipt.ProductId)
	if not player or not product then
		return false
	end

	local userId = receipt.PlayerId
	local credit = DataService.creditProduct(userId, receipt.PurchaseId, product)
	if credit == "NoSession" then
		warn(`[Products] sem dados de {userId}: o recibo {receipt.PurchaseId} fica pendente`)
		return false
	end

	if credit == "Credited" then
		PlayerProductsService.publishSelfRevives(player)
		notifyCredit(player, product)
	end

	return DataService.waitForPurchaseSave(userId, receipt.PurchaseId)
end

local function processReceipt(receipt: Receipt): any
	return if grantReceipt(receipt)
		then Enum.ReceiptDecision.Processed
		else Enum.ReceiptDecision.NotProcessedYet
end

-- Só os produtos daqui: outra feature pode registrar o próprio tratamento para os dela
local function bindReceipts()
	local productIds: { number } = {}
	for _, product in ProductConfig.Products do
		if product.Id ~= ProductConfig.NoProductId then
			table.insert(productIds, product.Id)
		end
	end
	if #productIds == 0 then
		return
	end

	local service = MarketplaceService :: any
	service:BindReceiptHandler(Enum.ReceiptType.DeveloperProduct, processReceipt, productIds)
end

function PlayerProductsService.init()
	DataService.observeSession(function(userId)
		local player = Players:GetPlayerByUserId(userId)
		if player then
			PlayerProductsService.publishSelfRevives(player)
		end
	end)
	bindReceipts()
end

-- nil sem dados carregados
function PlayerProductsService.getSelfRevives(player: Player): number?
	return DataService.getSelfRevives(player.UserId)
end

-- Não pausa a thread. false, sem gastar nada, se não houver saldo ou dados
function PlayerProductsService.spendSelfRevive(player: Player): boolean
	local isSpent = DataService.spendSelfRevive(player.UserId)
	PlayerProductsService.publishSelfRevives(player)

	return isSpent
end

-- Avisa cada compra creditada, uma vez por compra
function PlayerProductsService.observeCredit(observer: CreditObserver)
	table.insert(creditObservers, observer)
end

return table.freeze(PlayerProductsService)
