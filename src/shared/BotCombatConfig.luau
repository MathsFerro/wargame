--!strict
-- Como os bots enxergam, escolhem alvos e atiram. Dano, cadência, pente e recarga são os do
-- WeaponConfig. Tempos em segundos, distâncias em studs e ângulos em graus.

-- Sorteado entre os dois a cada uso
export type Range = { read Min: number, read Max: number }

-- Quantos tiros saem seguidos e quanto o bot espera até os próximos
export type Burst = { read Shots: Range, read Pause: Range }

export type Difficulty = {
	read Weight: number, -- chance em relação às demais
	read Reaction: Range, -- de ver um inimigo até poder atirar nele
	-- Raio do cone em que o tiro é sorteado, com a mira assentada, e o teto com todos os fatores
	read Error: number,
	read MaxError: number,
	-- Anda de lado e recua para recarregar. Sem isto, luta parado
	read IsMobile: boolean,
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
		Reaction = range(0.8, 1.2),
		Error = 6,
		MaxError = 12,
		IsMobile = false,
		Bursts = table.freeze({
			MP5 = burst(range(2, 3), range(1, 1.4)),
			M14 = burst(range(1, 1), range(1.3, 1.7)),
		}),
	}),
	-- Médio
	table.freeze({
		Weight = 40,
		Reaction = range(0.5, 0.8),
		Error = 5.5,
		MaxError = 11,
		IsMobile = true,
		Bursts = table.freeze({
			MP5 = burst(range(3, 5), range(1, 1.4)),
			M14 = burst(range(1, 1), range(1.1, 1.5)),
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
		MemoryDuration = 3, -- olhando para onde o alvo sumiu, sem atirar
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
		FirstShotScale = 2,
		SettleTime = 1.5,
		MovingTargetScale = 1.3,
		MovingSelfScale = 1.25,
		BlockedRetryDelay = 0.2, -- com um aliado ou uma parede na linha de tiro
	}),

	-- O corpo virado para o alvo
	Facing = table.freeze({
		MaxShootingAngle = 25, -- mais virado que isto para o lado, ainda não atira
		Responsiveness = 20, -- do giro do corpo
		PitchInterval = 0.2, -- entre dois avisos da inclinação da mira aos clients
	}),

	-- Atirando há Delay no mesmo alvo sem causar dano, ou lutando há tanto tempo sem sair de Radius, o
	-- bot segue pela rota por RouteDuration, ainda atirando
	Standoff = table.freeze({ Delay = 12, Radius = 8, RouteDuration = 5 }),

	-- Passos curtos, fora do caminho
	Maneuver = table.freeze({
		StrafeDistance = range(3, 6),
		Pause = range(0.2, 0.7), -- entre um passo e outro
		RetreatDistance = 8, -- uma vez por recarga
		ApproachStep = 8,
		ApproachDistance = 30, -- da construção que fecha a passagem
		MaxStep = 2, -- diferença de altura do chão até onde ele anda
		ArrivalDistance = 1,
		GoalTimeout = 1.5,
		RetryDelay = 0.5, -- sem lugar para onde andar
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

	IdleReloadRatio = 0.3, -- sem alvo, recarrega com esta parte do pente ou menos
}

return table.freeze(BotCombatConfig)
