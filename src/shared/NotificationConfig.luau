--!strict
-- Avisos curtos em texto, em volta da mira. Tempos em segundos e medidas em pixels.

local SettingsConfig = require(script.Parent.SettingsConfig)

export type Style = {
	VerticalScale: number, -- centro do aviso, em fração da altura da tela
	Size: Vector2, -- em tela estreita, o texto quebra
	Font: Font,
	TextSize: number,
	TextColor: Color3,
	StrokeColor: Color3,
	Duration: number,
	DisplayOrder: number,
}

local ERROR_FONT = Font.fromEnum(Enum.Font.GothamBold)
local ERROR_COLOR = Color3.fromRGB(255, 80, 70)
local ERROR_STROKE_COLOR = Color3.fromRGB(20, 0, 0)
-- Em 667x375, entre o marcador de acerto (até y 224) e as caveiras de eliminação, e abaixo do
-- LEVEL UP da tela de morte (até y 228)
local BELOW_CROSSHAIR = 0.645

local NotificationConfig = {
	StrokeTransparency = 0.2,

	-- Uma ação recusada. Um pouco acima da mira
	Error = table.freeze({
		VerticalScale = 0.32,
		Size = Vector2.new(360, 48),
		Font = ERROR_FONT,
		TextSize = 20,
		TextColor = ERROR_COLOR,
		StrokeColor = ERROR_STROKE_COLOR,
		Duration = 1.8,
		DisplayOrder = 0,
	}) :: Style,
	-- Igual, com o jogador morto: abaixo dos botões da tela de morte, que no toque ficam no alto
	DeathError = table.freeze({
		VerticalScale = BELOW_CROSSHAIR,
		Size = Vector2.new(360, 22),
		Font = ERROR_FONT,
		TextSize = 20,
		TextColor = ERROR_COLOR,
		StrokeColor = ERROR_STROKE_COLOR,
		Duration = 1.8,
		DisplayOrder = 0,
	}) :: Style,
	-- Uma notícia, e não um erro. A largura não chega ao "Crouch" em 667x375
	Info = table.freeze({
		VerticalScale = BELOW_CROSSHAIR,
		Size = Vector2.new(190, 22),
		Font = SettingsConfig.Menu.TitleFont,
		TextSize = 22,
		TextColor = Color3.fromRGB(240, 240, 240),
		StrokeColor = Color3.fromRGB(0, 0, 0),
		Duration = 4,
		DisplayOrder = 31, -- acima de tudo, inclusive do loadout (10) e do loading do mapa (30)
	}) :: Style,
}

return table.freeze(NotificationConfig)
