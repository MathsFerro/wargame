--!strict
-- Valores do barra de recarga e do ícone de eliminação, no centro da tela.

local CombatHudConfig = {
	ReloadBar = table.freeze({
		Width = 32, -- em pixels
		Height = 4,
		OffsetY = 22, -- do centro da tela até o topo da barra, abaixo da mira
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.3,
		ProgressColor = Color3.fromRGB(255, 190, 50),
	}),
	KillIcon = table.freeze({
		Duration = 1.2, -- segundos na tela antes de encolher
		ExitDuration = 0.2,
		OffsetY = 80, -- abaixo do centro da tela, abaixo da barra de recarga
		StartScale = 2.2,
		Color = Color3.new(1, 1, 1),
		DetailColor = Color3.fromRGB(190, 40, 40), -- olhos, nariz e dentes
		OutlineColor = Color3.new(0, 0, 0),
		OutlineThickness = 2,
		Spring = table.freeze({
			Frequency = 7,
			DampingRatio = 0.7,
		}),
	}),
}

return table.freeze(CombatHudConfig)
