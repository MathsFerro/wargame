--!strict
-- Terra no HUD: medidas em pixels, cores e molas. Só visual.

local DirtCounterConfig = {
	LeftMargin = 12, -- a mesma da vida
	-- Do rodapé, no tablet por toque. No resto, a terra fica logo acima da vida
	CornerBottomMargin = 12,
	HealthGap = 8,

	-- Cubo de terra à esquerda da quantidade
	Icon = table.freeze({
		FieldOfView = 20,
		CameraDistance = 5.2,
		CameraDirection = Vector3.new(1, 0.8, 1).Unit,
		Ambient = Color3.fromRGB(150, 150, 150),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-0.3, -1, -0.8),
	}),
	TextColor = Color3.fromRGB(255, 255, 255),
	TextStrokeTransparency = 0.4,
	SpendColor = Color3.fromRGB(255, 60, 50),
	GainColor = Color3.fromRGB(150, 235, 120), -- do "+N"
	GainRise = 22, -- quanto o "+N" sobe enquanto some

	-- O número parte de 1 e recebe um empurrão: para cima no ganho, para baixo no gasto
	PulseSpring = table.freeze({ Frequency = 4, DampingRatio = 0.4 }),
	GainImpulse = 9,
	SpendImpulse = -7,
	-- Volta do vermelho à cor normal
	FlashSpring = table.freeze({ Frequency = 1.5, DampingRatio = 1 }),
	-- Subida do "+N", de 0 (visível) a 1 (sumiu)
	GainSpring = table.freeze({ Frequency = 1, DampingRatio = 1 }),
}

return table.freeze(DirtCounterConfig)
