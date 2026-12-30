--!strict
-- Catálogo do martelo: o que dá para construir, quanto custa e quanta vida tem. Uma construção
-- nova entra aqui, com o modelo dela no ConstructionModelModule.

local BarbedWireConfig = require(script.Parent.BarbedWireConfig)

export type Id = "Wall" | "Ramp" | "Sandbags" | "BarbedWire"

-- O que mirar em uma peça igual faz: "Stack" põe a nova em cima, com o mesmo ângulo, e "Climb"
-- continua a subida para a frente e para cima, se o olhar acompanhar
export type UpwardSnap = "Stack" | "Climb"

export type Construction = {
	Id: Id,
	DisplayName: string,
	Cost: number, -- em terra
	-- Volume ocupado, em studs: largura (de uma ponta à outra), altura e profundidade
	Size: Vector3,
	MaxHealth: number,
	UpwardSnap: UpwardSnap?,
	-- Peças do mesmo grupo se encaixam lado a lado, pelas pontas
	SideGroup: string,
	-- Só se encaixa de lado em quem está virado para o mesmo lado, e não apenas alinhado
	HasFront: boolean?,
	IgnoresBuilder: boolean?, -- pode nascer onde o próprio construtor está
	-- Não colide: o tiro atravessa, nada se sobrepõe a ela e ela não serve de apoio
	IsPassable: boolean?,
}

local function define(construction: Construction): Construction
	return table.freeze(construction)
end

local CATALOG: { [string]: Construction } = {
	Wall = define({
		Id = "Wall",
		DisplayName = "Metal Wall",
		Cost = 8,
		Size = Vector3.new(6, 6, 0.9),
		MaxHealth = 450,
		UpwardSnap = "Stack",
		SideGroup = "Line",
	}),
	Ramp = define({
		Id = "Ramp",
		DisplayName = "Wood Ramp",
		Cost = 6,
		Size = Vector3.new(6, 6, 6),
		MaxHealth = 300,
		UpwardSnap = "Climb",
		SideGroup = "Ramp",
		HasFront = true,
		IgnoresBuilder = true,
	}),
	Sandbags = define({
		Id = "Sandbags",
		DisplayName = "Sandbags",
		Cost = 4,
		Size = Vector3.new(6, 3, 1.5),
		MaxHealth = 1200,
		UpwardSnap = "Stack",
		SideGroup = "Line",
	}),
	BarbedWire = define({
		Id = "BarbedWire",
		DisplayName = "Barbed Wire",
		Cost = 3,
		Size = BarbedWireConfig.Size,
		MaxHealth = 225, -- só a pá tira: o tiro atravessa
		SideGroup = "Line",
		IsPassable = true,
	}),
}

local ConstructionConfig = {
	Catalog = table.freeze(CATALOG),
	-- No menu
	Order = table.freeze({ "Wall", "Ramp", "Sandbags", "BarbedWire" } :: { Id }),

	Tag = "Construction", -- além da tag de bloco destrutível
	MaxHealthAttribute = "MaxHealth",
	OwnerAttribute = "OwnerUserId",
	TeamAttribute = "BuilderTeam", -- o time do dono quando construiu
	CostAttribute = "Cost",
	IdAttribute = "ConstructionId",
	-- CFrame do centro do volume, virado para a direção de construção. A peça principal pode ter
	-- outro, como a tábua inclinada da rampa
	VolumeAttribute = "Volume",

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
