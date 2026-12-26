--!strict
-- Velocidades de andar e regras da corrida. O server é quem aplica a velocidade; o client decide o
-- sentido e usa o resto para a entrada. Velocidades em studs/s e tempos em segundos.
-- A velocidade mirando é de cada arma (WeaponConfig.AimWalkSpeed).

local MovementConfig = {
	NormalWalkSpeed = 16,
	SprintWalkSpeed = 22,
	-- Desvio entre o movimento e a frente da câmera. Para começar a correr vale o primeiro, acima
	-- de 45 graus para a diagonal ter folga no joystick. Correndo vale o segundo, maior, para a
	-- corrida não ligar e desligar no limite
	SprintStartAngle = math.rad(50),
	SprintStopAngle = math.rad(55),
	ResumeDelay = 0.3, -- após o fim de uma ação que interrompe, até a corrida voltar
	MinSprintStartInterval = 0.1, -- entre dois começos de corrida no server
	SprintKeys = table.freeze({ Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift }),
	-- Atributo publicado no personagem, para os outros clients posarem os braços
	SprintingAttribute = "IsSprinting",
}

return table.freeze(MovementConfig)
