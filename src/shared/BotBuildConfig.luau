--!strict
-- Como os bots constroem. As peças são as do ConstructionConfig, e a obra, a do ConstructionSiteConfig.
-- Tempos em segundos, distâncias em studs e ângulos em graus.

local ConstructionConfig = require(script.Parent.ConstructionConfig)

export type Range = { read Min: number, read Max: number }

export type Piece = {
	read Id: ConstructionConfig.Id,
	read Side: number, -- quantas peças para o lado da primeira, na mesma linha
	read Level: number, -- quantas acima dela
}

-- O que o bot constrói de uma vez, uma peça depois da outra. A primeira fica no chão, à frente dele
export type Blueprint = { read Weight: number, read Pieces: { Piece } }

local function range(min: number, max: number): Range
	return table.freeze({ Min = min, Max = max })
end

local function piece(id: ConstructionConfig.Id, side: number?, level: number?): Piece
	return table.freeze({ Id = id, Side = side or 0, Level = level or 0 })
end

local function blueprint(weight: number, pieces: { Piece }): Blueprint
	return table.freeze({ Weight = weight, Pieces = table.freeze(pieces) })
end

local BotBuildConfig = {
	IsEnabled = true,

	-- A cada parada de propósito (a pausa no meio ou no posto de defesa), sem inimigo à vista
	Chance = 0.45,
	FirstDelay = range(10, 45), -- do nascimento até a primeira tentativa
	Cooldown = range(45, 110), -- do bot, depois de começar uma construção
	RetryDelay = 10, -- depois de um lugar que não serviu

	MaxPerTeam = 20, -- peças e obras dos bots de um time no mapa ao mesmo tempo
	MinSpacing = 18, -- de uma construção nova até outra dos bots do mesmo time

	Distance = 4.5, -- à frente do bot, até a primeira peça
	MaxYaw = 25, -- para cada lado da direção da base inimiga
	-- O chão ali precisa ser plano e estar na altura dos pés dele
	GroundProbe = 4, -- acima e abaixo dos pés, entre os quais o chão é procurado
	MaxStep = 1.5, -- dos pés até o chão do ponto
	MaxSlope = 1, -- entre o meio e as pontas da peça
	EdgeInset = 0.5, -- das pontas para dentro, onde o chão é medido
	-- Depois do tempo das batidas, ele desiste: o lugar ficou ocupado
	Slack = 3,

	Blueprints = table.freeze({
		blueprint(4, { piece("Sandbags") }),
		blueprint(2, { piece("Sandbags"), piece("Sandbags", 1) }),
		blueprint(2, { piece("Sandbags"), piece("Sandbags", 0, 1) }),
		blueprint(2, { piece("WindowWall") }),
		blueprint(2, { piece("Wall"), piece("Sandbags", 1) }),
		blueprint(1, { piece("WindowWall"), piece("Wall", -1) }),
	}),
}

return table.freeze(BotBuildConfig)
