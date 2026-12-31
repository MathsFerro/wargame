--!strict
-- Developer Products (compras que podem se repetir): o Id no Creator Hub e o que cada um entrega.

export type Product = {
	Id: number,
	SelfRevives: number, -- quantos entram no saldo
}

-- Id 0 enquanto o produto não existir: nada é consultado no Roblox nem vendido. O preço não fica
-- aqui: é o do Roblox
local NO_PRODUCT_ID = 0

local PRODUCTS: { [string]: Product } = {
	SelfReviveSingle = { Id = NO_PRODUCT_ID, SelfRevives = 1 },
	SelfReviveTriple = { Id = NO_PRODUCT_ID, SelfRevives = 3 },
}

for _, product in PRODUCTS do
	table.freeze(product)
end

local ProductConfig = {
	NoProductId = NO_PRODUCT_ID,
	Products = table.freeze(PRODUCTS),
	-- Atributo do Player com o saldo, só para o client exibir. Ausente sem dados carregados
	SelfRevivesAttribute = "SelfRevives",
}

return table.freeze(ProductConfig)
