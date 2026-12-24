--!strict
-- Aparência do eliminador e giro da câmera de morte.

local ELIMINATOR_COLOR = Color3.fromRGB(255, 0, 0)

local DeathCamConfig = {
	-- Preenchido e através das paredes, para não se confundir com o contorno dos aliados
	Highlight = table.freeze({
		FillColor = ELIMINATOR_COLOR,
		OutlineColor = ELIMINATOR_COLOR,
		FillTransparency = 0.5,
		OutlineTransparency = 0,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	}),
	TurnSpring = table.freeze({
		Frequency = 3,
		DampingRatio = 1, -- sem ultrapassar o eliminador
	}),
}

return table.freeze(DeathCamConfig)
