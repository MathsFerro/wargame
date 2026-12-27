--!strict
-- Visual das barras de progresso do HUD (docs/refs/ui/Progressbar). Medidas em pixels.

local ProgressBarConfig = {
	OutlineColor = Color3.fromRGB(42, 30, 62),
	OutlineThickness = 2,
	TrackColor = Color3.fromRGB(60, 46, 86),
	FillPadding = 1, -- entre o contorno e o preenchimento
	Shine = table.freeze({
		SideInset = 3,
		TopInset = 1,
		Height = 2,
		Transparency = 0.5,
	}),
}

return table.freeze(ProgressBarConfig)
