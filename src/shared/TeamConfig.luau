--!strict
-- Times, regras de entrada e troca, respawn e identificação dos aliados.

local TeamConfig = {
	-- Os nomes precisam ser os dos Teams declarados em default.project.json
	Teams = table.freeze({
		table.freeze({
			Name = "Blue",
			Color = BrickColor.new("Bright blue"),
			HighlightColor = Color3.fromRGB(0, 110, 255),
			SpawnDirection = Vector3.zAxis, -- a base fica em -Z: nasce olhando para o centro
		}),
		table.freeze({
			Name = "Red",
			Color = BrickColor.new("Bright red"),
			HighlightColor = Color3.fromRGB(255, 30, 30),
			SpawnDirection = -Vector3.zAxis,
		}),
	}),
	MaxPlayersPerTeam = 10,
	-- Vantagem máxima, já contando quem entra, para um time aceitar a escolha
	MaxTeamAdvantage = 2,
	-- Quantos jogadores a menos o outro time precisa ter para liberar a troca
	MinSwitchDifference = 2,
	SpawnProtectionDuration = 3, -- segundos
	RespawnDelay = 8, -- segundos, contados da morte
	DeadAttribute = "IsDead", -- no Player, da morte até o personagem seguinte
	SwitchRequestCooldown = 1, -- segundos entre pedidos de troca
	ChooseRequestCooldown = 0.5, -- segundos entre pedidos de escolha
	IsSwitchButtonVisible = false,
	-- Tela "Choose a Team". Medidas em pixels de desenho: o conjunto é ampliado ou reduzido para
	-- caber na fração da tela
	SelectScreen = table.freeze({
		DisplayOrder = 12, -- acima do loadout (10) e abaixo do Settings (15)
		ScreenFraction = Vector2.new(0.68, 0.74),
		BackdropTransparency = 0.75,
		Title = "Choose a Team",
		TitleHeight = 80,
		TitleTextSize = 64,
		CardSize = 320, -- quadrado
		CardGap = 24,
		CardTextSize = 100,
		CardTransparency = 0.2,
		CardColors = table.freeze({
			Blue = Color3.fromRGB(30, 100, 150),
			Red = Color3.fromRGB(145, 55, 45),
		}),
		LockedText = "FULL",
		LockedTransparency = 0.6,
		LockedTextTransparency = 0.5,
		NoteTextSize = 30, -- do "FULL" e da mensagem de recusa
		NoteHeight = 36,
	}),
	-- Volta elíptica em torno do centro do mapa, por dentro das colinas
	OverviewCamera = table.freeze({
		Radius = Vector2.new(110, 250), -- em X e em Z, studs
		Height = 95,
		LookAt = Vector3.new(0, 10, 0),
		LapDuration = 120, -- segundos por volta
	}),
	-- Só o contorno, na cor forte do time, através das paredes (valores iniciais)
	AllyHighlight = table.freeze({
		OutlineTransparency = 0,
		FillTransparency = 1,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		MaxDistance = 300, -- studs a partir da câmera
		VisibilityInterval = 0.1, -- segundos entre as conferências de distância e fumaça
	}),
	-- Losango sobre a cabeça dos aliados, através das paredes (valores iniciais)
	AllyMarker = table.freeze({
		Side = 7, -- pixels; o losango é um quadrado girado
		BoxSize = 14, -- pixels; precisa caber a diagonal e o contorno
		StrokeColor = Color3.fromRGB(20, 20, 20),
		StrokeThickness = 1,
		Height = 1.8, -- studs acima do centro da cabeça, para passar do capacete
		MaxDistance = 125, -- studs a partir da câmera
	}),
}

return table.freeze(TeamConfig)
