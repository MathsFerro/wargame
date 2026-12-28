--!strict
-- XP e nível: ganho, curva, os atributos do Player onde o server os publica e o visual do
-- widget. Medidas em pixels e tempos em segundos.

local ProgressionConfig = {
	XpPerPoint = 1, -- XP por ponto da partida
	DoDummiesGiveXp = true, -- eliminar boneco de teste dá a XP de uma kill, sem pontos no placar

	-- XP para passar de um nível ao próximo. Só a XP total é salva: mudar a curva muda o nível
	-- de quem já joga. Sem nível máximo
	Curve = table.freeze({
		FirstLevel = 500, -- do nível 1 para o 2
		IncreasePerLevel = 250, -- a mais em cada nível seguinte
	}),

	Attributes = table.freeze({
		Xp = "ProgressXp", -- XP total
		Level = "ProgressLevel",
	}),

	ChatPrefix = "[{level}] ",

	LevelUp = table.freeze({
		Text = "Level Up! {level}",
		Duration = 2, -- no lugar do texto de XP
		SoundName = "LevelUpSound", -- em ReplicatedStorage.Sounds, montado no Studio
	}),

	-- No estilo de docs/refs/ui/Level
	Widget = table.freeze({
		Duration = 4, -- na tela depois do último ganho
		XpText = "{current} / {needed} XP",

		Width = 270,
		Height = 28,
		Margin = 8, -- até o canto superior direito, a mesma do killfeed
		ReservedHeight = 32, -- quanto o killfeed desce para o widget caber acima
		TextWidth = 104,
		Spacing = 6, -- entre o texto e a barra
		BarHeight = 12,
		OutlineThickness = 2,
		MaxTextSize = 15,

		TextColor = Color3.new(1, 1, 1),
		OutlineColor = Color3.new(0, 0, 0),
		TrackColor = Color3.fromRGB(20, 20, 22),
		FillColor = Color3.fromRGB(255, 200, 40),
		DiamondColor = Color3.fromRGB(35, 37, 42),
		DiamondBorderColor = Color3.fromRGB(200, 205, 212),

		-- Brilho em volta do widget ao subir de nível: camadas cada vez maiores e mais fracas
		Glow = table.freeze({
			Color = Color3.fromRGB(255, 215, 80),
			Layers = 3,
			-- Quanto cada camada passa da anterior, em cada lado. O total (Layers vezes isto) não pode
			-- passar de ReservedHeight - Height, para o brilho não encostar no killfeed
			LayerSize = 1,
			Transparency = 0.6, -- de cada camada, no auge
			Spring = table.freeze({ Frequency = 0.5, DampingRatio = 1 }), -- como o brilho some
		}),
	}),
}

return table.freeze(ProgressionConfig)
