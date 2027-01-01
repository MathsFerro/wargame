--!strict
-- Nível que cada item do loadout exige, pelo Id do catálogo, e o Game Pass que o libera antes.
-- Item sem nível é livre, menos os de PACK_NAMES, que nenhum nível libera.

local REQUIRED_LEVELS: { [string]: number } = {
	Binoculars = 2,
	Rifle = 2,
	Kar98k = 3,
	M870 = 4,
	P90 = 4,
	AK47 = 7,
	FAMAS = 9,
	M249 = 10,
	AWM = 13,
	AA12 = 14,
	VSS = 16,
	Minigun = 20,
	Glock18 = 3,
	M1911 = 6,
	MauserC96 = 9,
	MK23 = 11,
	Revolver = 12,
	SawedOff = 14,
	DesertEagle = 15,
	MedKit = 5,
	Smoke = 5,
	ShieldBox = 8,
}

-- Itens liberados só pelo Game Pass de um pacote, com o nome dele. Não entram em REQUIRED_LEVELS
local PACK_NAMES: { [string]: string } = {
	Vector = "Starter Pack",
}

-- Id do Game Pass no Creator Hub, dos itens do loadout e dos passes avulsos. 0 enquanto não existir:
-- nada é consultado no Roblox e o botão de compra não aparece. O preço não fica aqui: é o do Roblox
local PASS_IDS: { [string]: number } = {
	Rifle = 2136676792,
	M870 = 2136804445,
	AK47 = 2136389533,
	M249 = 2136387586,
	AWM = 2136619218,
	Kar98k = 2136754668,
	P90 = 2136692893,
	FAMAS = 2136385591,
	AA12 = 2136429091,
	VSS = 2136796479,
	Minigun = 2136311880,
	Glock18 = 2136740962,
	M1911 = 2136678914,
	MauserC96 = 2136926277,
	MK23 = 2136533266,
	Revolver = 2136341538,
	SawedOff = 2136541460,
	DesertEagle = 2136341539,
	MedKit = 2136652781,
	Smoke = 2136345810,
	ShieldBox = 2136573075,
	Binoculars = 2136776599,
	-- O do Starter Pack. Só cadastrar com o pacote pronto: a venda abre sozinha com o Id
	Vector = 2136902370,
	-- Mais capacidade de terra (não são itens do loadout). A ordem está no BlockPlacementConfig
	DirtCapacity1 = 2136882360,
	DirtCapacity2 = 2136425241,
	DirtCapacity3 = 2136874387,
	-- Pá com terra em dobro (BlockPlacementConfig)
	DoubleDirt = 2136684803,
	-- Passe VIP (VipConfig), que não é item. Só cadastrar com as cinco vantagens prontas
	Vip = 2136545295,
}

local UnlockConfig = {
	BaseLevel = 1, -- o de quem não tem dados carregados
	RequiredLevels = table.freeze(REQUIRED_LEVELS),
	PackNames = table.freeze(PACK_NAMES),
	LockedMessage = "Item is locked", -- resposta do server a um pedido com item bloqueado

	NoPassId = 0,
	PassIds = table.freeze(PASS_IDS),
	-- Atributo do Player com que o server avisa o client da posse (seguido do Id do item)
	OwnedAttributePrefix = "OwnsPass_",

	Server = table.freeze({
		-- Consultas na entrada enquanto a chamada ao Roblox falhar
		JoinCheckAttempts = 5,
		JoinCheckDelay = 5, -- segundos entre elas
		-- Esperas, em segundos, entre as consultas depois de uma compra, caso a posse demore a
		-- aparecer ou a chamada falhe. A primeira também separa as consultas de janelas canceladas
		PurchaseCheckDelays = table.freeze({ 2, 4, 8, 16, 30, 60 }),
		-- Intervalo mínimo, em segundos, entre as novas consultas de um passe ainda não confirmado
		RecheckInterval = 30,
	}),
}

return table.freeze(UnlockConfig)
