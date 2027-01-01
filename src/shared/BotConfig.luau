--!strict
-- Bots que ocupam as vagas sem jogador. Tempos em segundos e distâncias em studs.

local BotConfig = {
	IsEnabled = true,
	-- Fora do jogo publicado até o combate dos bots estar pronto
	IsStudioOnly = true,

	-- Um por vaga, para baixo. Longe de -1 porque os jogadores de um teste local do Studio têm
	-- UserId negativo pequeno
	FirstId = -1001,
	FolderName = "Bots", -- em ReplicatedStorage: a identidade de cada bot
	Attributes = table.freeze({
		Id = "BotId", -- na identidade e no personagem
		Name = "BotName",
		Team = "BotTeam",
		Leaving = "IsLeaving", -- só enquanto espera para dar lugar a um jogador
	}),
	CharacterTag = "BotCharacter",

	Label = "BOT", -- no lugar do nível no Scoreboard e ao lado do nome no killfeed

	Weapons = table.freeze({ "MP5", "M14" }), -- sorteada a cada nascimento

	-- Cada bot fica com o mesmo tom enquanto ocupa a vaga
	SkinTones = table.freeze({
		Color3.fromRGB(255, 219, 184),
		Color3.fromRGB(241, 194, 150),
		Color3.fromRGB(217, 160, 115),
		Color3.fromRGB(178, 122, 82),
		Color3.fromRGB(133, 87, 58),
		Color3.fromRGB(94, 61, 43),
	}),

	SpawnInterval = 0.05, -- entre dois nascimentos, quando vários bots entram juntos
	SpawnEdgeMargin = 3, -- da borda do SpawnLocation até o bot
	SpawnMinDistance = 4, -- na horizontal, de um bot que nasce até qualquer personagem vivo
	SpawnAttempts = 10, -- pontos sorteados em cada SpawnLocation atrás dessa distância
	TemplateRetryDelay = 5, -- quando o Roblox não entrega o modelo do corpo

	Exit = table.freeze({
		MaxWait = 5, -- por um bom momento; depois, o bot sai mesmo assim
		SafeDistance = 60, -- sem jogador vivo até aqui, ele sai na hora
		CheckInterval = 0.5,
	}),

	-- Até 6 letras, para caber inteiros no Scoreboard e no killfeed. Precisa haver pelo menos um por vaga
	Names = table.freeze({
		"Ace",
		"Badger",
		"Bandit",
		"Bishop",
		"Blaze",
		"Bolt",
		"Buck",
		"Cobra",
		"Comet",
		"Cooper",
		"Dash",
		"Diesel",
		"Duke",
		"Echo",
		"Falcon",
		"Flint",
		"Ghost",
		"Hawk",
		"Hunter",
		"Jax",
		"Knox",
		"Lucky",
		"Mack",
		"Moose",
		"Nova",
		"Otter",
		"Fox",
		"Pixel",
		"Ranger",
		"Rex",
		"Rocky",
		"Rusty",
		"Scout",
		"Shadow",
		"Spike",
		"Storm",
		"Tank",
		"Turbo",
		"Viper",
		"Wolf",
	}),
}

return table.freeze(BotConfig)
