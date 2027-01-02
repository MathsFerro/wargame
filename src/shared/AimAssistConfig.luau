--!strict
-- Ajudas de mira de quem joga por toque: aim assist e tiro automático. Só no client: o server
-- decide o tiro e o dano como sempre. Distâncias em studs, ângulos em radianos e tempos em segundos.

-- Fatores de 0 a 1
export type Strength = {
	TurnScale: number, -- velocidade do giro que sobra com um inimigo perto da mira
	FollowScale: number, -- quanto do movimento do alvo a câmera acompanha
	PullSpeed: number, -- por segundo, com que a mira é puxada para o corpo
}

local HIP: Strength = table.freeze({ TurnScale = 0.6, FollowScale = 0.5, PullSpeed = math.rad(15) })
local AIMING: Strength =
	table.freeze({ TurnScale = 0.5, FollowScale = 0.6, PullSpeed = math.rad(20) })

local AimAssistConfig = {
	-- Aim assist na rotação da câmera
	Camera = table.freeze({
		IsEnabled = true, -- false o desliga para todos, sem mexer na câmera nem no tiro automático
		Angle = math.rad(10), -- folga em volta da mira com BaseFieldOfView; menor com zoom
		BaseFieldOfView = 70, -- em graus
		MaxDistance = 250,
		Hip = HIP,
		Aiming = AIMING, -- mirando pela arma
		-- O toque pode não gerar movimento em todos os frames: o giro vale até isto depois do último
		TurnGrace = 0.1,
		MaxFollowSpeed = math.rad(150), -- por segundo; limita saltos do alvo
		MaxFollowDeltaTime = 1 / 20, -- um frame lento não aumenta o limite além disto
		-- Desvio da mira até o corpo que ainda conta como estar sobre ele
		OnBodyAngle = math.rad(0.1),
		MaxSightChecks = 6, -- raios por frame até desistir de achar um ponto visível
		-- Quantos desses cada inimigo tem na primeira passada; os que sobram vão para o resto do corpo.
		-- Com 2, a primeira cobre 3 inimigos, e a cabeça que estiver na folga entra nela
		FirstSightChecksPerCharacter = 2,
	}),

	AutoFire = table.freeze({
		IsEnabled = false, -- desativado por enquanto: sem tiro automático e sem o ajuste no menu
		MaxDistance = 250, -- menos se a queda de dano ou o alcance da arma terminar antes
		ReactionTime = 0.15, -- com o inimigo na mira, até o primeiro tiro
		-- Espera pela resposta do server a um pedido de recarga, para um tiro não a interromper
		ReloadResponseTimeout = 1,
	}),
}

return table.freeze(AimAssistConfig)
