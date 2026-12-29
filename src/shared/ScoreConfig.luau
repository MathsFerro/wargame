--!strict
-- Pontos da partida: quanto vale cada ação e os atributos do Player onde o server os publica.
-- A tela de eliminação mostra os mesmos valores.

local ScoreConfig = {
	Points = table.freeze({
		Kill = 50,
		HeadshotBonus = 25, -- somado ao da kill
		Assist = 20,
		FlagCapture = 100,
		FlagReturn = 25, -- só a devolução feita por um jogador
	}),
	Attributes = table.freeze({
		Score = "MatchScore",
		Kills = "MatchKills",
		Assists = "MatchAssists",
		Deaths = "MatchDeaths",
	}),
}

return table.freeze(ScoreConfig)
