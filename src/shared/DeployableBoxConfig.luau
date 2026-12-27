--!strict
-- O que toda caixa que se solta no chão tem em comum: queda, destruição, barra de vida e sons.
-- Há uma caixa por jogador, de qualquer tipo. Distâncias em studs.

local TeamConfig = require(script.Parent.TeamConfig)

local DeployableBoxConfig = {
	-- Uma caixa de cada tipo por jogador, com o servidor cheio
	PoolSize = TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams,

	-- Como os raios e a colocação de blocos reconhecem uma caixa de qualquer tipo
	Tag = "DeployableBox",
	TeamAttribute = "Team", -- nome do time do dono
	HealthAttribute = "Health", -- acertos que ainda aguenta
	PositionAttribute = "Position", -- centro da base
	ExpiresAtAttribute = "ExpiresAt", -- no relógio do server (GetServerTimeNow)

	Lifetime = 180, -- segundos no mapa até sumir sozinha

	DropDistance = 4,
	MinDropDistance = -1, -- colado numa parede, recua até aqui
	DropStep = 0.25, -- de quanto em quanto se procura um lugar em que ela caiba
	Size = Vector3.new(1.6, 0.84, 1.08), -- volume da caixa no chão, igual ao dos modelos
	Clearance = 0.35, -- folga até paredes e rampas
	ResettleLift = 0.6, -- de que altura ela volta a cair quando perde o apoio
	MaxFallDistance = 500, -- sem apoio até aqui, a caixa caiu do mapa

	HitsToDestroy = 5, -- tiros ou golpes de pá de inimigos

	HeldScale = 0.65, -- tamanho do item na mão em relação à caixa no chão

	HealthBar = table.freeze({
		Size = UDim2.fromOffset(44, 6),
		Height = 1.5, -- acima do corpo da caixa
		MaxDistance = 125, -- studs a partir da câmera
		BackgroundColor = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.3,
		FillColor = Color3.fromRGB(85, 210, 95),
	}),

	-- Anel no centro da caixa que esvazia até ela sumir, visto só de perto
	Timer = table.freeze({
		Diameter = 26, -- em pixels, no meio da faixa do anel
		Thickness = 5,
		Segments = 16,
		Gap = 1, -- em pixels, entre um gomo e outro
		-- O anel inteiro muda de cor com o tempo: verde no começo, amarelo na metade e
		-- vermelho no fim
		Color = Color3.fromRGB(40, 220, 40),
		HalfColor = Color3.fromRGB(255, 215, 0),
		EndColor = Color3.fromRGB(235, 30, 30),
		MaxDistance = 12, -- studs a partir da câmera
		CameraOffset = 1.2, -- studs à frente do centro, para a própria caixa não o esconder
		UpdateInterval = 0.5, -- segundos
	}),

	-- Sounds montados no Studio, em ReplicatedStorage.Sounds
	Sounds = table.freeze({
		DeployName = "DeployEquipmentSound", -- na caixa solta, para quem está perto
		DestroyName = "CrackSound", -- na caixa destruída, para quem está perto
		MinDistance = 5,
		MaxDistance = 40,
	}),
}

return table.freeze(DeployableBoxConfig)
