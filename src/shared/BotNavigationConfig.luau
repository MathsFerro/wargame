--!strict
-- Como os bots andam: por onde vão até o meio do mapa, quando correm e o que fazem ao travar. Tempos
-- em segundos, distâncias em studs e velocidades em studs/s.

-- Uma posição em X que leva da base ao meio. Spread é o desvio lateral máximo, sorteado
export type Lane = { read X: number, read Spread: number }

-- Uma parada no caminho da base ao meio
export type Row = {
	read Distance: number, -- até o centro do mapa, em Z
	-- Até aqui há muro mais alto que o pulo: o caminho sem pulos, pelas passagens, é tentado antes
	read AvoidsJumps: boolean?,
}

export type MapRoutes = {
	read Lanes: { Lane }, -- em ordem, porque a vizinha é a seguinte na lista
	read Rows: { Row }, -- da base para o meio
}

local function lane(x: number, spread: number): Lane
	return table.freeze({ X = x, Spread = spread })
end

local function row(distance: number, avoidsJumps: boolean?): Row
	return table.freeze({ Distance = distance, AvoidsJumps = avoidsJumps })
end

local OPEN_ROWS: { Row } = table.freeze({
	row(300),
	row(211),
	row(128),
	row(55),
})

-- Pelo id do MapConfig. Um mapa sem entrada deixa os bots parados na base, com aviso no console
local ROUTES: { [string]: MapRoutes } = {
	Trenches = table.freeze({
		-- As das pontas contornam o monte
		Lanes = table.freeze({ lane(-136, 4), lane(-60, 6), lane(0, 6), lane(60, 6), lane(136, 4) }),
		Rows = table.freeze({
			row(300, true),
			row(211, true),
			row(128, true),
			-- Entre a última trincheira e o monte: ela só se passa sem pular, e ele só pulando
			row(81, true),
			row(55),
		}),
	}),
	Canyon = table.freeze({
		Lanes = table.freeze({ lane(-30, 6), lane(-10, 6), lane(10, 6), lane(30, 6) }),
		Rows = OPEN_ROWS,
	}),
	Forest = table.freeze({
		Lanes = table.freeze({ lane(-125, 6), lane(-70, 6), lane(0, 6), lane(70, 6), lane(125, 6) }),
		Rows = OPEN_ROWS,
	}),
}

local BotNavigationConfig = {
	Routes = table.freeze(ROUTES),

	-- Pontos entre os quais os bots circulam, em Z, na própria faixa ou em uma vizinha
	Middle = table.freeze({
		Rows = table.freeze({ -55, 0, 55 }),
		MinPause = 2,
		MaxPause = 5,
	}),

	MaxLegDistance = 100, -- de cada trecho calculado
	ArrivalDistance = 4, -- conta como chegada a um ponto

	Ground = table.freeze({
		ProbeHeight = 190, -- de onde o chão é procurado, abaixo do teto do mapa
		BodyRadius = 1.5, -- o chão em volta do ponto precisa ter quase a mesma altura
		-- Do ponto ocupado até os que o substituem
		AlternativeDistance = 5,
	}),

	-- Pela distância até o centro, em Z. A folga entre as duas impede que a corrida oscile
	Sprint = table.freeze({
		StopDistance = 90,
		StartDistance = 100,
		IdleGrace = 0.5, -- a espera curta pelo próximo trecho não a interrompe
	}),

	DecisionInterval = 1 / 8,

	Paths = table.freeze({
		MaxPerSecond = 10, -- de todos os bots
		MaxConcurrent = 4,
		BotInterval = 1, -- entre dois cálculos do mesmo bot
		-- Quanto um caminho cortado antes de um muro precisa avançar para valer a pena. Maior que o
		-- ArrivalDistance, senão ele acabaria sem o bot andar
		MinCutGain = 6,
	}),
	Agent = table.freeze({
		-- O do torso. Acima de 1, o Roblox arredonda para 2, e o cálculo quase nunca vê o vão de 3 da
		-- Door Wall
		Radius = 1,
		Height = 5,
	}),
	-- Quanto a cunha que torna a rampa visível para os caminhos fica abaixo da face da tábua
	RampWedgeDrop = 0.1,
	-- De lado: os postes que mostram ao cálculo uma parede girada que ele não viu
	SealPostSize = 1.5,
	-- O normal é 1
	Costs = table.freeze({ Water = 3, BarbedWire = 20 }),

	Steps = table.freeze({
		JumpDistance = 5, -- do ponto mais alto até onde o pulo começa
		ClimbTolerance = 2.5, -- com ele mais que isto acima dos pés, ainda falta subir
		SupportProbeRise = 1, -- acima de um ponto do caminho, de onde se procura o apoio dele
		ProfileSpacing = 1, -- entre as medidas de altura ao longo de um pulo alto
	}),

	-- O espaço do corpo entre as peças
	Clearance = table.freeze({
		-- De onde o cálculo parte até a peça mais próxima. A menos de cerca de 1, ele começaria no alto dela
		StartDistance = 2,
		ProbeCount = 8, -- direções em que ela é procurada
		HeadHeight = 4.7, -- acima dos pés
		BodyHalfWidth = 1.1, -- o torso tem 1; cabe no vão de 3 da Door Wall
		-- Com uma peça na linha até o ponto seguinte, o atual só é largado a menos que isto
		CloseReach = 1.25,
	}),

	-- Sem avançar MinAdvance, na horizontal, há tanto tempo
	Stuck = table.freeze({
		MinAdvance = 2,
		DetourDelay = 1.5, -- pula e desvia, e repete a cada tanto entre as outras duas
		ReplanDelay = 3, -- recalcula o caminho
		LaneDelay = 8, -- troca de faixa
		DetourDistance = 4,
		DetourDuration = 0.4,
	}),

	-- Preso: tanto tempo sem chegar a nenhum ponto e sem caminho válido ou sem sair da área
	Trapped = table.freeze({
		Delay = 20,
		AreaRadius = 12,
		RetryInterval = 5, -- entre as tentativas de quem não pode voltar à base
		-- Só volta à base sem jogador vivo até aqui e sem dano há tanto tempo
		SafeDistance = 60,
		DamageDelay = 10,
	}),

	-- No client, com as animações do R6 padrão do Roblox
	Animation = table.freeze({
		WalkId = "rbxassetid://180426354",
		JumpId = "rbxassetid://125750702",
		FallId = "rbxassetid://180436148",
		WalkSpeed = 14.5, -- com que a animação de andar roda na velocidade normal
		MinMovingSpeed = 0.75,
		-- Acima disto na vertical, o apoio é conferido, porque uma rampa também sobe e desce
		MinAirSpeed = 3,
		FadeTime = 0.1,
		UpdateInterval = 0.1,
	}),
}

return table.freeze(BotNavigationConfig)
