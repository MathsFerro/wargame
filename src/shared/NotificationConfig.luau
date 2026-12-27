--!strict
-- Aviso curto em texto no centro da tela, um pouco acima da mira. Tempos em segundos.

local NotificationConfig = {
	VerticalScale = 0.32, -- fração da altura da tela
	Width = 360, -- em pixels; em tela estreita, o texto quebra
	Height = 48,
	TextSize = 20,
	TextColor = Color3.fromRGB(255, 80, 70),
	StrokeColor = Color3.fromRGB(20, 0, 0),
	StrokeTransparency = 0.2,
	Duration = 1.8,
}

return table.freeze(NotificationConfig)
