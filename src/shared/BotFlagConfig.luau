--!strict
-- Como os bots jogam pela bandeira. As regras dela são as do FlagConfig. Tempos em segundos e distâncias
-- em studs.

local BotFlagConfig = {
	UpdateInterval = 1, -- entre duas distribuições das tarefas de um time

	-- Parte dos bots do time em cada papel. O resto luta no meio
	Roles = table.freeze({ Attack = 0.4, Defend = 0.25 }),

	-- Quantos bots, os mais perto, cuidam de cada bandeira que não está na base
	Errands = table.freeze({
		Returners = 2, -- da própria, caída
		Chasers = 4, -- de quem carrega a própria
		ImpasseChasers = 8, -- com ela fora da base há ImpasseDelay
		ImpasseDelay = 60,
		Retakers = 2, -- da inimiga, caída
		Escorts = 3, -- do jogador que carrega a inimiga
		EscortRange = 150, -- só quem está até aqui dele
	}),

	-- Só para pegar a bandeira na base, e só para bots
	TakeLimits = table.freeze({
		MatchStartDelay = 180,
		CaptureCooldown = 300, -- desde a última captura de um bot do próprio time
	}),

	-- Com um jogador aliado até esta distância da bandeira inimiga, o bot o deixa pegá-la por este tempo
	PlayerTurn = table.freeze({ Distance = 20, Duration = 5 }),

	TouchDistance = 6, -- dentro do alcance do toque, para um empurrão não o cancelar
	RushDistance = 30, -- até a bandeira que ele vai tocar: aqui não para por causa de um inimigo
	-- Com um inimigo até aqui, quem não para anda e atira; sem nenhum, corre
	CarrierWalkDistance = 60,
	-- Quão para dentro da zona de captura o portador para, à espera da própria bandeira
	ZoneMargin = 1,

	Escort = table.freeze({
		Distance = 10, -- de quem ele acompanha
		StopDistance = 13, -- a partir daqui já está ao lado
		ResumeDistance = 18, -- parado, só volta a andar a mais que isto
	}),

	-- Pontos em volta da própria bandeira
	Guard = table.freeze({
		MinDistance = 12,
		MaxDistance = 30,
		MinPause = 5,
		MaxPause = 10,
		ArrivalDistance = 8, -- o lugar exato pode estar ocupado
	}),

	-- Quem vai até uma bandeira, atrás dela ou escoltando para pouco em cada luta: somados MaxStop parado, avança
	-- andando e atirando. A luta acaba depois de CalmDelay sem inimigo
	Press = table.freeze({ MaxStop = 4, CalmDelay = 5 }),
}

return table.freeze(BotFlagConfig)
