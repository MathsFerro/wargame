--!strict
-- Catálogo de arremessáveis e valores do arremesso, do voo, da explosão e dos efeitos. O server é
-- quem aplica; o client usa no loadout, na barra, na linha e nos efeitos.
-- Um arremessável novo é uma entrada em Throwables e o visual, com a mesma chave, no
-- ViewModelConfig.Items (peças na mão, com uma peça "Grip") e no HeldPoseConfig.Poses.
-- Distâncias em studs, tempos em segundos e velocidades em studs por segundo.

export type Explosion = {
	Radius: number, -- alcance do dano em personagens, construções, caixas e arame
	FullDamageRadius: number, -- até aqui, dano máximo
	MaxDamage: number,
	MinDamage: number, -- na borda do raio; entre os dois, cai em linha reta
	BlockRadius: number, -- blocos de terra com o centro até aqui quebram
	FloorBlockRadius: number, -- o mesmo, nos blocos do chão
	ConstructionDamage: number, -- no raio inteiro, mesmo atrás de cobertura
	ConstructionDamageById: { [string]: number }, -- substitui o ConstructionDamage na construção
}

export type Throwable = {
	Id: string, -- também é o nome da Tool e a arma no killfeed e nas estatísticas
	DisplayName: string,
	Description: string, -- texto ao jogador, na tela de loadout
	MenuOrder: number, -- desempate na tela de loadout entre itens do mesmo nível
	Count: number, -- unidades por nascimento
	FuseDuration: number, -- do arremesso até explodir ou abrir
	-- O que acontece ao fim do FuseDuration. Os valores da nuvem ficam no SmokeConfig
	FuseEffect: "Explosion" | "Smoke",
	Explosion: Explosion?, -- só em quem explode
}

-- O que o server envia de um arremesso aceito. ThrownAt usa o GetServerTimeNow
export type Flight = {
	Id: number,
	ThrowableId: string,
	Position: Vector3,
	Velocity: Vector3,
	ThrownAt: number,
}

local GRENADE: Throwable = table.freeze({
	Id = "Grenade",
	DisplayName = "Grenade",
	Description = "Throw it behind cover. It explodes after a moment.",
	MenuOrder = 1,
	Count = 2,
	FuseDuration = 1.5,
	FuseEffect = "Explosion" :: "Explosion",
	Explosion = table.freeze({
		Radius = 19.3,
		FullDamageRadius = 5.5,
		MaxDamage = 100,
		MinDamage = 30,
		BlockRadius = 8.3,
		FloorBlockRadius = 4.5,
		ConstructionDamage = 150,
		ConstructionDamageById = table.freeze({
			Sandbags = 600, -- 2 granadas derrubam a barricada
		}),
	}),
})

local SMOKE: Throwable = table.freeze({
	Id = "Smoke",
	DisplayName = "Smoke",
	Description = "Throw it to block the view. It does no damage.",
	MenuOrder = 2,
	Count = 2,
	FuseDuration = 1.5,
	FuseEffect = "Smoke" :: "Smoke",
})

local THROWABLES: { [string]: Throwable } = {
	[GRENADE.Id] = GRENADE,
	[SMOKE.Id] = SMOKE,
}

local ThrowableConfig = {
	Throwables = table.freeze(THROWABLES),
	DefaultThrowable = GRENADE.Id,
	DrawDuration = 0.25, -- tempo de saque: após o item aparecer, ainda não é arremessado
	ThrowInterval = 1, -- entre dois arremessos
	EmptyMessage = "You're out of grenades",

	-- Publicado pelo server no personagem a cada arremesso aceito (GetServerTimeNow)
	ThrownAtAttribute = "ThrownAt",

	-- Só visual
	Animation = table.freeze({
		-- Duração do gesto. A volta ao item anterior espera por ele
		Duration = 0.3,
		-- Braço direito de quem é visto pelos outros: sai erguido e termina à frente
		StartArm = table.freeze({ Pitch = math.rad(170), Yaw = math.rad(5), Extend = 0.2 }),
		EndArm = table.freeze({ Pitch = math.rad(35), Yaw = math.rad(15), Extend = 0.2 }),
		SpinPerStud = 0.7, -- giro do item no ar, em radianos por stud percorrido
	}),

	-- Cerca de 60 studs de alcance. A linha, o projétil e o server usam os mesmos valores
	Flight = table.freeze({
		Speed = 68,
		UpwardSpeed = 12, -- soma à velocidade, para o arco subir olhando reto
		Gravity = 100,
		TimeStep = 1 / 30,
		Radius = 0.4, -- do corpo que bate no mundo
		Restitution = 0.4, -- fração da velocidade contra a superfície que volta no quique
		Friction = 0.75, -- fração da velocidade ao longo da superfície que sobra
		RestSpeed = 6, -- abaixo disso, no chão, para de quicar
		-- De onde sai, a partir da cabeça: à direita e um pouco abaixo, para a linha não ficar
		-- escondida na mira
		HandRight = 1,
		HandDown = 0.3,
	}),

	Server = table.freeze({
		DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
		ThrowIntervalTolerance = 0.1,
		MaxOriginDistance = 6, -- da cabeça até a origem enviada pelo client
		DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
		RequestBurst = 3,
		RequestsPerSecond = 4,
	}),

	-- Linha pontilhada até o primeiro impacto
	Line = table.freeze({
		Color = Color3.fromRGB(255, 255, 255),
		Transparency = 0.25,
		DotSize = 0.2,
		ImpactDotSize = 0.6,
		Spacing = 2,
		StartDistance = 3, -- sem pontos colados na câmera
		MaxDots = 60,
		-- O cálculo da linha pesa no celular: ela só é refeita se a cabeça ou a mira mudarem além
		-- da folga, no máximo a cada MinRefreshInterval, e de tempos em tempos para o mundo
		MinRefreshInterval = 1 / 30,
		IdleRefreshInterval = 0.2,
		PositionTolerance = 0.05,
		DirectionTolerance = 0.002, -- distância entre os vetores unitários da mira
	}),

	-- Explosão em blocos, só no client. O "Low" tira a fumaça e os pedacinhos
	Effect = table.freeze({
		MaxDistance = 300, -- da câmera
		MaxActive = 6,
		Flash = table.freeze({
			Color = Color3.fromRGB(255, 190, 70),
			Count = 5,
			Size = 12.4,
			Duration = 0.25,
		}),
		Smoke = table.freeze({
			Color = Color3.fromRGB(110, 105, 100),
			Count = 7,
			Size = 5.5,
			Spread = 5.5,
			Rise = 6.9,
			Duration = 0.9,
		}),
		Debris = table.freeze({
			Color = Color3.fromRGB(70, 60, 50),
			Count = 8,
			Size = 0.83,
			Speed = 35.9,
			Gravity = 80,
			Duration = 0.6,
		}),
	}),

	-- Sound montado no Studio, em ReplicatedStorage.Sounds: o arremesso, de onde o item sai
	ThrowSound = table.freeze({
		Name = "SwishSound",
		MinDistance = 5,
		MaxDistance = 40, -- da câmera; além disso, nem toca
		Voices = 3,
	}),

	-- Sound montado no Studio, em ReplicatedStorage.Sounds: a explosão
	Sound = table.freeze({
		Name = "ExplosionSound",
		MinDistance = 15,
		MaxDistance = 250,
		Voices = 4,
	}),
}

return table.freeze(ThrowableConfig)
