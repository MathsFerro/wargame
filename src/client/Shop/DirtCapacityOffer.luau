--!strict
-- O que o card de mais terra da loja mostra, conforme os passes que o jogador tem. Só para a tela:
-- o máximo é decidido no server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DirtCapacityModule = require(ReplicatedStorage.Shared.Modules.DirtCapacityModule)
local LoadoutPassServiceClient = require(script.Parent.Parent.Loadout.LoadoutPassServiceClient)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)

local texts = ShopConfig.Texts

export type Offer = {
	title: string,
	detail: string,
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
		title = fill(texts.DirtTitle, values),
		detail = fill(if passKey then texts.DirtDescription else texts.DirtFullDescription, values),
		passKey = passKey,
	}
end

return table.freeze(DirtCapacityOffer)
