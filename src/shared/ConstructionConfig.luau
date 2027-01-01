--!strict
-- Catálogo do martelo: o que dá para construir, quanto custa e quanta vida tem. Uma construção
-- nova entra aqui, com o modelo dela no ConstructionModelModule.

local BarbedWireConfig = require(script.Parent.BarbedWireConfig)

export type Id =
	"Wall"
	| "WindowWall"
	| "DoorWall"
	| "Ramp"
	| "Floor"
	| "Ladder"
	| "Sandbags"
	| "BarbedWire"

-- O que mirar em uma peça do mesmo AimGroup faz: "Stack" põe a nova em cima, com o mesmo ângulo, e
-- "Climb" continua a subida para a frente e para cima, se o olhar acompanhar
export type UpwardSnap = "Stack" | "Climb"

-- De onde um chão sai quando se mira a peça: do eixo dela ("Line"), da borda de cima ("Slope") ou
-- de uma das quatro bordas ("Edges")
export type FloorAnchor = "Line" | "Slope" | "Edges"

-- Onde uma escada se encosta na peça: na frente e atrás ("Sides") ou nas quatro bordas ("Edges")
export type LadderMount = "Sides" | "Edges"

export type Construction = {
	Id: Id,
	DisplayName: string,
	Cost: number, -- em terra
	-- Volume ocupado, em studs: largura (de uma ponta à outra), altura e profundidade
	Size: Vector3,
	MaxHealth: number,
	UpwardSnap: UpwardSnap?,
	AimGroup: string?,
	FloorAnchor: FloorAnchor?, -- sem ela, mirar a peça não encaixa um chão
	IsFloor: boolean?, -- sai da peça mirada pela FloorAnchor dela
	SnapsToFloorEdge: boolean?, -- fica em pé sobre a borda mirada de um chão
	-- Peças do mesmo grupo se encaixam lado a lado, pelas pontas. Sem grupo, não há esse encaixe
	SideGroup: string?,
	-- Só se encaixa de lado em quem está virado para o mesmo lado, e não apenas alinhado
	HasFront: boolean?,
	IgnoresBuilder: boolean?, -- pode nascer onde o próprio construtor está
	-- O construtor com os pés até isto abaixo do topo não ocupa o lugar: ele sobe na peça
	BuilderStep: number?,
	-- Não colide: o tiro atravessa, nada se sobrepõe a ela e ela não serve de apoio
	IsPassable: boolean?,
	-- No reparo, mirar em qualquer ponto do volume conta, inclusive nos vãos: o raio passaria por eles
	RepairsByVolume: boolean?,
	-- Sem o tranco a cada hit de reparo: peças demais para mover sem parar no celular
	SkipsRepairKnock: boolean?,
	-- Quanto pode entrar no chão. Se o desnível exigir mais, o lugar é recusado. Sem ele, vale o
	-- limite comum, e em um desnível maior a peça sobra no ar do lado baixo
	MaxEmbed: number?,
	NeedsFace: boolean?, -- só fica encostada em uma face vertical, que decide o ângulo
	LadderMount: LadderMount?, -- sem ele, a peça não aceita escada
	-- Distância mínima do meio da peça ao centro da escada, para ela não tapar o vão
	LadderClearance: number?,
}

local function define(construction: Construction): Construction
	return table.freeze(construction)
end

local CATALOG: { [string]: Construction } = {
	Wall = define({
		Id = "Wall",
		DisplayName = "Metal Wall",
		Cost = 5,
		Size = Vector3.new(6, 6, 0.9),
		MaxHealth = 450,
		UpwardSnap = "Stack",
		AimGroup = "Wall",
		FloorAnchor = "Line",
		SnapsToFloorEdge = true,
		SideGroup = "Line",
		LadderMount = "Sides",
	}),
	WindowWall = define({
		Id = "WindowWall",
		DisplayName = "Window Wall",
		Cost = 8,
		Size = Vector3.new(6, 6, 0.9),
		MaxHealth = 450,
		UpwardSnap = "Stack",
		AimGroup = "Wall",
		FloorAnchor = "Line",
		SnapsToFloorEdge = true,
		SideGroup = "Line",
		LadderMount = "Sides",
		LadderClearance = 2,
	}),
	DoorWall = define({
		Id = "DoorWall",
		DisplayName = "Door Wall",
		Cost = 5,
		Size = Vector3.new(6, 6, 0.9),
		MaxHealth = 450,
		UpwardSnap = "Stack",
		AimGroup = "Wall",
		FloorAnchor = "Line",
		SnapsToFloorEdge = true,
		SideGroup = "Line",
		MaxEmbed = 0.5, -- mais que isso, e ninguém passa em pé pelo vão
		LadderMount = "Sides",
		LadderClearance = 2,
	}),
	Ramp = define({
		Id = "Ramp",
		DisplayName = "Wood Ramp",
		Cost = 3,
		Size = Vector3.new(6, 6, 6),
		MaxHealth = 300,
		UpwardSnap = "Climb",
		AimGroup = "Ramp",
		FloorAnchor = "Slope",
		SideGroup = "Ramp",
		HasFront = true,
		IgnoresBuilder = true,
	}),
	Floor = define({
		Id = "Floor",
		DisplayName = "Wood Floor",
		Cost = 2,
		Size = Vector3.new(6, 0.5, 6), -- quadrado: as quatro bordas se encaixam
		MaxHealth = 300,
		FloorAnchor = "Edges",
		IsFloor = true,
		SideGroup = "Floor",
		BuilderStep = 1,
		LadderMount = "Edges",
	}),
	Ladder = define({
		Id = "Ladder",
		DisplayName = "Wood Ladder",
		Cost = 2,
		Size = Vector3.new(2, 6, 0.5),
		MaxHealth = 150,
		NeedsFace = true,
		RepairsByVolume = true,
	}),
	Sandbags = define({
		Id = "Sandbags",
		DisplayName = "Sandbags",
		Cost = 6,
		Size = Vector3.new(6, 3, 1.5),
		MaxHealth = 1200,
		UpwardSnap = "Stack",
		AimGroup = "Sandbags",
		SideGroup = "Line",
		LadderMount = "Sides",
	}),
	BarbedWire = define({
		Id = "BarbedWire",
		DisplayName = "Barbed Wire",
		Cost = 3,
		Size = BarbedWireConfig.Size,
		MaxHealth = 225, -- só a pá tira: o tiro atravessa
		SideGroup = "Line",
		IsPassable = true,
		RepairsByVolume = true,
		SkipsRepairKnock = true,
	}),
}

local ConstructionConfig = {
	Catalog = table.freeze(CATALOG),
	-- No menu
	Order = table.freeze({
		"Wall",
		"WindowWall",
		"DoorWall",
		"Ramp",
		"Floor",
		"Ladder",
		"Sandbags",
		"BarbedWire",
	} :: { Id }),

	-- Chapa das paredes, a parte que colide. Medidas em studs
	Sheet = table.freeze({
		Thickness = 0.3,
		Inset = 0.15, -- das pontas, do pé e do topo do volume até ela
	}),
	-- Vão da janela, centrado na largura. Mais estreito que um jogador deitado, para ninguém passar
	Window = table.freeze({
		Width = 1.8,
		Height = 2,
		Bottom = 3.5, -- do pé da parede
	}),
	-- Vão da porta, centrado na largura e aberto até o pé da parede. Um jogador em pé tem 5 studs
	Door = table.freeze({
		Width = 3,
		Height = 5.5,
	}),
	-- Partes da escada que colidem e param tiros. O último degrau fica rente ao topo, e os degraus
	-- continuam no mesmo espaço em duas escadas empilhadas
	Rungs = table.freeze({
		Count = 6,
		Height = 0.4,
		Depth = 0.3,
		RailWidth = 0.3,
	}),
	-- Tábua do chão, a parte que colide
	FloorPlank = table.freeze({
		Thickness = 0.3,
		Inset = 0.05, -- do topo do volume até ela: no mesmo plano do topo da parede, piscaria
	}),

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

	-- A vida volta bem devagar, só nas construções: durante a partida, quem conserta é o martelo
	-- (RepairConfig). Tempos em segundos
	Regeneration = table.freeze({
		Delay = 60, -- sem tomar dano até a vida começar a voltar
		Amount = 1, -- de vida a cada intervalo
		Interval = 1,
	}),

	-- A construção avermelha conforme perde vida, até este tanto de BlockConfig.DamageColor.
	-- Moderado de propósito: mesmo quase destruída, o vermelho não é forte
	MaxTint = 0.45,

	-- Menu de escolha, visível só com o martelo na mão. Medidas em pixels
	Menu = table.freeze({
		PreviousKey = Enum.KeyCode.Q,
		NextKey = Enum.KeyCode.E,
		InventoryGap = 2, -- até o nome do item equipado, sobre a barra de itens
		TextColor = Color3.fromRGB(255, 255, 255),
		MissingColor = Color3.fromRGB(255, 120, 110), -- terra insuficiente
		-- No teclado, sutil
		Keyboard = table.freeze({
			Width = 240,
			Height = 24,
			TextSize = 13,
			ButtonWidth = 40,
		}),
		-- No toque, destacado e com alvos grandes
		Touch = table.freeze({
			Width = 238,
			ButtonGap = 4, -- até o "Crouch", em tela estreita
			Height = 46,
			TextSize = 14,
			ButtonWidth = 52,
		}),
	}),
}

return table.freeze(ConstructionConfig)
