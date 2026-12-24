--!strict
-- Aparência da arma provisória e valores de recuo e balanço. Tudo aqui é só visual.
-- Posições em studs e ângulos em radianos, relativos à câmera.

local ViewModelConfig = {
	Gun = {
		-- Para trocar pelo modelo final, ajuste RestOffset e substitua a montagem no ViewModel
		RestOffset = CFrame.new(0.6, -0.6, -1.6),
		Parts = {
			{
				Name = "Slide",
				Size = Vector3.new(0.26, 0.28, 1.05),
				Offset = CFrame.new(0, 0.15, -0.2),
				Color = Color3.fromRGB(58, 60, 66),
			},
			{
				Name = "Grip",
				Size = Vector3.new(0.23, 0.55, 0.32),
				Offset = CFrame.new(0, -0.22, 0.16) * CFrame.Angles(math.rad(-12), 0, 0),
				Color = Color3.fromRGB(34, 34, 38),
			},
			{
				Name = "Trigger",
				Size = Vector3.new(0.06, 0.16, 0.08),
				Offset = CFrame.new(0, -0.07, -0.1),
				Color = Color3.fromRGB(20, 20, 22),
			},
			{
				Name = "FrontSight",
				Size = Vector3.new(0.06, 0.08, 0.08),
				Offset = CFrame.new(0, 0.33, -0.65),
				Color = Color3.fromRGB(20, 20, 22),
			},
			{
				Name = "RearSight",
				Size = Vector3.new(0.18, 0.08, 0.08),
				Offset = CFrame.new(0, 0.33, 0.24),
				Color = Color3.fromRGB(20, 20, 22),
			},
		},
	},

	Recoil = {
		Spring = { Frequency = 5, DampingRatio = 0.6 },
		KickImpulse = Vector3.new(0, 1.5, 12), -- velocidade somada a cada tiro
		PitchImpulse = 9,
		YawImpulse = 2, -- sorteado para os dois lados
		RollImpulse = 3, -- sorteado para os dois lados
		MaxKick = 0.35,
		MaxRotation = 0.25,
	},

	-- Arma ao andar, pular e aterrissar
	Motion = {
		Spring = { Frequency = 4, DampingRatio = 0.6 },
		BobAmplitude = Vector2.new(0.06, 0.045),
		JumpImpulse = -2,
		LandImpulse = -4,
		MaxOffset = 0.2,
	},

	-- Arma atrasando quando a câmera vira
	Turn = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 },
		AnglePerSpeed = 0.03, -- radianos de atraso para cada radiano por segundo de giro
		MaxAngle = 0.12,
	},

	-- Câmera (Humanoid.CameraOffset)
	Camera = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 },
		BobAmplitude = Vector2.new(0.08, 0.06),
		JumpImpulse = -2,
		LandImpulse = -5,
		MaxOffset = 0.25,
	},

	Walk = {
		CyclesPerSecond = 1.4, -- ciclos de passada (dois passos cada) na velocidade de referência
		ReferenceSpeed = 16,
		MinSpeed = 0.5,
	},
}

return table.freeze(ViewModelConfig)
