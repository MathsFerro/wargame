--!strict
-- Catálogo do martelo: o que dá para construir, quanto custa e quanta vida tem. Uma construção
-- nova entra aqui, com o modelo dela no ConstructionModelModule.

export type Id = "Block" | "Wall" | "Ramp" | "Sandbags" | "BarbedWire"

-- Como uma peça igual se encaixa na que já existe: sempre acima dela
export type Stack = {
	Advance: number, -- quantas células para a frente
	KeepsFacing: boolean, -- true copia o giro da de baixo; false exige olhar no mesmo sentido
}

export type Construction = {
	Id: Id,
	DisplayName: string,
	Cost: number, -- em terra
	-- Tamanho em células da grade: largura, altura e profundidade para a frente
	Footprint: Vector3,
	-- Sem ele, é o bloco de terra, que segue as regras do BlockConfig
	MaxHealth: number?,
	RepeatsOnHold: boolean, -- segurando o toque, continua construindo
	Stack: Stack?, -- sem ele, não há encaixe em outra igual
	IgnoresBuilder: boolean?, -- pode nascer onde o próprio construtor está
	-- Fica sobre a linha da grade, na borda da célula mirada do lado de quem constrói, e não
	-- ocupa célula
	IsOnGridLine: boolean?,
	-- Só cabe nos quadrados de TileCells células da grade, como no Fortnite, e se apoia também na
	-- construção ao lado
	IsTileAligned: boolean?,
	-- Profundidade da peça sobre a linha, em studs
	Thickness: number?,
	-- Não colide: o tiro atravessa, a célula dela fica ocupada e ela não serve de apoio
	IsPassable: boolean?,
}

local function define(construction: Construction): Construction
	return table.freeze(construction)
end

local CATALOG: { [string]: Construction } = {
	Block = define({
		Id = "Block",
		DisplayName = "Dirt Block",
		Cost = 1,
		Footprint = Vector3.new(1, 1, 1),
		RepeatsOnHold = true,
	}),
	Wall = define({
		Id = "Wall",
		IsTileAligned = true,
		DisplayName = "Metal Wall",
		Cost = 8,
		Footprint = Vector3.new(2, 2, 1),
		MaxHealth = 450,
		RepeatsOnHold = false,
		Stack = table.freeze({ Advance = 0, KeepsFacing = true }),
		IsOnGridLine = true,
		Thickness = 0.3,
	}),
	Ramp = define({
		Id = "Ramp",
		IsTileAligned = true,
		DisplayName = "Wood Ramp",
		Cost = 6,
		Footprint = Vector3.new(2, 2, 2),
		MaxHealth = 300,
		RepeatsOnHold = false,
		Stack = table.freeze({ Advance = 2, KeepsFacing = false }),
		IgnoresBuilder = true,
	}),
	Sandbags = define({
		Id = "Sandbags",
		IsTileAligned = true,
		DisplayName = "Sandbags",
		Cost = 4,
		Footprint = Vector3.new(2, 1, 1),
		MaxHealth = 1200,
		RepeatsOnHold = false,
		Stack = table.freeze({ Advance = 0, KeepsFacing = true }),
		IsOnGridLine = true,
		Thickness = 1.5,
	}),
	BarbedWire = define({
		Id = "BarbedWire",
		DisplayName = "Barbed Wire",
		Cost = 3,
		Footprint = Vector3.new(2, 1, 1),
		MaxHealth = 225, -- só a pá tira: o tiro atravessa
		RepeatsOnHold = false,
		IsPassable = true,
	}),
}

local ConstructionConfig = {
	Catalog = table.freeze(CATALOG),
	-- No menu
	Order = table.freeze({ "Block", "Wall", "Ramp", "Sandbags", "BarbedWire" } :: { Id }),

	TileCells = 2, -- lado de um quadrado das peças IsTileAligned, em células

	Tag = "Construction", -- além da tag de bloco destrutível
	MaxHealthAttribute = "MaxHealth",
	OwnerAttribute = "OwnerUserId",
	TeamAttribute = "BuilderTeam", -- o time do dono quando construiu
	CostAttribute = "Cost",
	-- De onde a peça foi construída, para a próxima se encaixar
	IdAttribute = "ConstructionId",
	AnchorAttribute = "Anchor",
	FacingAttribute = "Facing",

	ShovelDamage = 75, -- por golpe
	OwnerRefundRatio = 0.5, -- só quando o próprio dono destrói; arredonda para baixo

	-- Tranco a cada golpe, só no client. A mola vai de 0 (parada) a 1 (recuada) e volta
	HitSpring = table.freeze({
		Frequency = 7,
		DampingRatio = 0.7,
		Impulse = 96,
		Distance = 0.12, -- recuo com a mola em 1, em studs
	}),

	-- A vida volta devagar, só nas construções. Tempos em segundos
	Regeneration = table.freeze({
		Delay = 10, -- sem tomar dano até a vida começar a voltar
		Amount = 3, -- de vida a cada intervalo
		Interval = 1,
	}),

	-- A construção avermelha conforme perde vida, até este tanto de BlockConfig.DamageColor.
	-- Moderado de propósito: mesmo quase destruída, o vermelho não é forte
	MaxTint = 0.45,

	-- Menu de escolha, visível só com o martelo na mão. Medidas em pixels
	Menu = table.freeze({
		PreviousKey = Enum.KeyCode.Q,
		NextKey = Enum.KeyCode.E,
		BottomOffset = 98, -- acima da barra de itens e do nome do item equipado
		TextColor = Color3.fromRGB(255, 255, 255),
		MissingColor = Color3.fromRGB(255, 120, 110), -- terra insuficiente
		BackgroundColor = Color3.fromRGB(12, 12, 16),
		AccentColor = Color3.fromRGB(255, 205, 50),
		-- No teclado, sutil
		Keyboard = table.freeze({
			Width = 240,
			Height = 24,
			TextSize = 13,
			ButtonWidth = 40,
			BackgroundTransparency = 0.8,
			TextTransparency = 0.15,
		}),
		-- No toque, destacado e com alvos grandes
		Touch = table.freeze({
			Width = 250,
			Height = 46,
			TextSize = 17,
			ButtonWidth = 52,
			BackgroundTransparency = 0.25,
			TextTransparency = 0,
		}),
	}),
}

return table.freeze(ConstructionConfig)
