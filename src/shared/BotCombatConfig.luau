--!strict
-- Como os bots enxergam, escolhem alvos e atiram. Dano, cadência, pente e recarga são os do
-- WeaponConfig. Tempos em segundos, distâncias em studs e ângulos em graus.

-- Sorteado entre os dois a cada uso
export type Range = { read Min: number, read Max: number }

-- Quantos tiros saem seguidos, na cadência da arma, e quanto o bot solta o gatilho até os próximos
export type Burst = { read Shots: Range, read Pause: Range }

export type Difficulty = {
	read Weight: number, -- chance em relação às demais
	read Reaction: Range, -- de ver um inimigo até poder atirar nele
	-- Raio do cone em que o tiro é sorteado, com a mira assentada, e o teto com todos os fatores
	read Error: number,
	read MaxError: number,
	-- Pula no meio da luta e recua para recarregar. Sem isto, só anda de lado
	read IsAgile: boolean,
	read Bursts: { [string]: Burst }, -- pelo id da arma
}

local function range(min: number, max: number): Range
	return table.freeze({ Min = min, Max = max })
end

local function burst(shots: Range, pause: Range): Burst
	return table.freeze({ Shots = shots, Pause = pause })
end

local DIFFICULTIES: { Difficulty } = table.freeze({
	-- Fácil
	table.freeze({
		Weight = 60,
		Reaction = range(0.4, 0.7),
		Error = 4.6,
		MaxError = 11,
		IsAgile = false,
		Bursts = table.freeze({
			MP5 = burst(range(9, 16), range(0.2, 0.45)),
			M14 = burst(range(3, 4), range(0.55, 0.9)),
		}),
	}),
	-- Médio
	table.freeze({
		Weight = 40,
		Reaction = range(0.25, 0.45),
		Error = 4.2,
		MaxError = 10,
		IsAgile = true,
		Bursts = table.freeze({
			MP5 = burst(range(14, 24), range(0.15, 0.35)),
			M14 = burst(range(3, 6), range(0.45, 0.8)),
		}),
	}),
})

-- Até onde o bot atira com cada arma
local FIRE_RANGES: { [string]: number } = table.freeze({ MP5 = 100, M14 = 150 })

local BotCombatConfig = {
	-- Sorteada quando o bot ocupa a vaga
	Difficulties = DIFFICULTIES,
	FireRanges = FIRE_RANGES,

	Sight = table.freeze({
		Range = 150,
		ConeAngle = 120, -- na horizontal, em volta de para onde ele olha
		AwareDistance = 15, -- até aqui percebe também pelas costas
		SearchInterval = 0.25, -- entre duas buscas por inimigos
		CheckInterval = 0.2, -- entre duas conferências do alvo atual
		MaxCandidates = 3, -- conferidos por busca, do mais perto ao mais longe
		MaxQueriesPerFrame = 8, -- de todos os bots somados; o resto espera na fila
		RosterInterval = 0.1, -- por quanto tempo a lista de quem está vivo serve a todos
	}),

	Target = table.freeze({
		MemoryDuration = 2, -- de olho em onde o alvo sumiu, sem atirar
		AttackerMemory = 3, -- quem o feriu há até isto tem prioridade
		MinHoldTime = 1.5, -- com um alvo, antes de trocar por outro
		MaxBotsPerPlayer = 2, -- atirando nele; em outro bot, não há limite
		ClaimMargin = 5, -- quanto mais perto do jogador um bot precisa estar para tomar a vez de outro
		-- Com a linha de tiro tampada há tanto tempo, a vez fica para qualquer outro, e este só volta a
		-- disputá-la de igual para igual depois do segundo tempo
		ClaimBlockedDelay = 1.5,
		ClaimBlockedCooldown = 3,
	}),

	Aim = table.freeze({
		-- O erro começa multiplicado e cai em linha reta até o normal
		FirstShotScale = 1.8,
		SettleTime = 1.2,
		MovingTargetScale = 1.25,
		MovingSelfScale = 1.25,
		-- Com o gatilho segurado, o erro cresce em linha reta até SprayScale ao longo de SprayShots tiros
		-- seguidos, e volta ao normal quando o bot o solta
		SprayScale = 1.45,
		SprayShots = 5,
		BlockedRetryDelay = 0.2, -- com um aliado ou uma parede na linha de tiro
	}),

	-- O corpo virado para o alvo
	Facing = table.freeze({
		MaxShootingAngle = 30, -- mais virado que isto para o lado, ainda não atira
		Responsiveness = 20, -- do giro do corpo, de olho em um alvo
		CalmResponsiveness = 6, -- só vigiando o lugar
		MaxTurnSpeed = 9, -- em rad/s: o corpo não vira de uma vez
		PitchInterval = 0.2, -- entre dois avisos da inclinação da mira aos clients
	}),

	-- Atirando há Delay no mesmo alvo sem causar dano, ou lutando há tanto tempo sem sair de Radius, o
	-- bot segue pela rota por RouteDuration, ainda atirando
	Standoff = table.freeze({ Delay = 12, Radius = 12, RouteDuration = 5 }),

	-- Passos curtos, fora do caminho. Atirando, o bot fica onde está; entre uma rajada e outra, na
	-- recarga e antes do primeiro tiro, anda de lado, um passo emendado no outro
	Maneuver = table.freeze({
		StrafeDistance = range(5, 10),
		-- Quanto do passo de lado vai também para a frente ou para trás, sorteado entre -Depth e Depth
		StrafeDepth = 0.5,
		-- Mais perto do alvo que isto, o passo de lado vai sempre um pouco para trás
		CrowdedDistance = 12,
		KeepSideChance = 0.35, -- de o próximo passo continuar para o mesmo lado
		JumpChance = 0.12, -- por passo de lado, só de quem é ágil
		-- Em vez de ficar parado durante a rajada, um passinho de lado antes
		ShuffleChance = 0.3,
		ShuffleDistance = range(2, 3.5),
		RetreatDistance = 8, -- uma vez por recarga
		ApproachStep = 8,
		ApproachDistance = 30, -- da construção que fecha a passagem
		MaxStep = 2, -- diferença de altura do chão até onde ele anda
		ArrivalDistance = 1,
		GoalTimeout = 1.5,
		RetryDelay = 0.25, -- sem lugar para onde andar
	}),

	-- Passagem fechada por uma construção inimiga
	Breach = table.freeze({
		StalledDelay = 8, -- sem avançar nem ter caminho, antes de procurar o que a fecha
		LaneChangeDelay = 3, -- o que a outra faixa tem para dar certo
		MaxDistance = 60, -- até a peça
		ProbeAngles = table.freeze({ 0, 20, -20, 45, -45 }),
		MaxBotsPerPiece = 4,
		Duration = 30, -- atirando nela, até desistir
		ObstructedTimeout = 3, -- com outra coisa na linha de tiro, até desistir
		SearchInterval = 2,
		GiveUpDelay = 10, -- até procurar de novo
		AimOvershoot = 2, -- studs além do ponto, para o raio não acabar antes da face
	}),

	-- Parado sem alvo, o bot olha em volta: de tempos em tempos, outro ponto até MaxTurn graus para
	-- cada lado de para onde estava virado ao parar
	Lookout = table.freeze({ MaxTurn = 70, Interval = range(0.9, 2.2), Distance = 20 }),

	IdleReloadRatio = 0.3, -- sem alvo, recarrega com esta parte do pente ou menos
}

return table.freeze(BotCombatConfig)
