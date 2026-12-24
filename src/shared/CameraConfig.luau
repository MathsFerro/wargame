--!strict
-- Valores da câmera em 3ª pessoa e da inclinação do personagem com a mira.
-- Distâncias em studs, ângulos em radianos e tempos em segundos.

local SEND_RATE = 10

local CameraConfig = {
	ThirdPerson = table.freeze({
		IsEnabled = false, -- desativada por enquanto: sem botão nem tecla
		ToggleKey = Enum.KeyCode.V,
		Distance = 10, -- fixa: não há zoom
		ShoulderOffset = 2, -- para a direita
		ShoulderHeight = 1.5, -- acima da raiz do personagem, onde a parede ao lado é procurada
		WallMargin = 0.5, -- folga mínima entre o ponto de vista e a parede
		WallEaseMargin = 1.5, -- folga buscada: a sobra até a mínima é onde o encurtamento é suave
		ShoulderSpring = table.freeze({ Frequency = 5, DampingRatio = 1 }),
	}),

	AimPitch = table.freeze({
		AttributeName = "AimPitch", -- publicado pelo server no personagem
		MaxAngle = math.rad(60), -- para cima e para baixo
		SendRate = SEND_RATE, -- envios por segundo, no máximo
		MinReceiveInterval = 0.5 / SEND_RATE, -- metade do envio, para aceitar a variação de rede
		SendThreshold = math.rad(2.5), -- variação que justifica um envio
		ResendInterval = 0.5, -- o envio não tem entrega garantida
		Spring = table.freeze({ Frequency = 8, DampingRatio = 1 }),
		SupportArmYaw = math.rad(45), -- o braço esquerdo vira para dentro, em direção à arma
	}),
}

return table.freeze(CameraConfig)
