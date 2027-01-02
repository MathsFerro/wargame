--!strict
-- O que o bloco de mais terra da loja mostra, conforme os passes que o jogador tem. Só para a tela:
-- o máximo é decidido no server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DirtCapacityModule = require(ReplicatedStorage.Shared.Modules.DirtCapacityModule)
local LoadoutPassServiceClient = require(script.Parent.Parent.Loadout.LoadoutPassServiceClient)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)

local texts = ShopConfig.Texts

export type Offer = {
	detail: string, -- o passo e o máximo carregado, antes e depois da compra
	passKey: string?, -- o próximo à venda; nil com todos comprados
}

local DirtCapacityOffer = {}

local function fill(text: string, values: { [string]: number }): string
	return (string.gsub(text, "{(%a+)}", function(name)
		return tostring(values[name])
	end))
end

function DirtCapacityOffer.read(): Offer
	local ownedCount, passKey = DirtCapacityModule.readPasses(LoadoutPassServiceClient.isOwned)
	local total = #BlockPlacementConfig.CapacityPasses
	local limit = DirtCapacityModule.getLimit(ownedCount)
	local values = {
		step = math.min(ownedCount + 1, total),
		total = total,
		limit = limit,
		nextLimit = DirtCapacityModule.getLimit(ownedCount + 1),
	}

	return {
		detail = fill(if passKey then texts.DirtStep else texts.DirtFull, values),
		passKey = passKey,
	}
end

return table.freeze(DirtCapacityOffer)
