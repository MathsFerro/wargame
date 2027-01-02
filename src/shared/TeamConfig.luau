--!strict
-- Times, regras de entrada e troca, respawn e identificação dos aliados.

local TeamConfig = {
	-- Os nomes precisam ser os dos Teams declarados em default.project.json
	Teams = table.freeze({
		table.freeze({
			Name = "Blue",
			Color = BrickColor.new("Bright blue"),
			HighlightColor = Color3.fromRGB(0, 110, 255),
			MenuColor = Color3.fromRGB(42, 95, 168), -- fundo do time no Scoreboard e na escolha de time
			MenuDarkColor = Color3.fromRGB(27, 58, 104), -- gomo vazio sobre esse fundo
			SpawnDirection = Vector3.zAxis, -- a base fica em -Z: nasce olhando para o centro
		}),
		table.freeze({
			Name = "Red",
			Color = BrickColor.new("Bright red"),
			HighlightColor = Color3.fromRGB(255, 30, 30),
			MenuColor = Color3.fromRGB(176, 58, 50),
			MenuDarkColor = Color3.fromRGB(110, 34, 30),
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
	-- Tela "Choose Your Team". Medidas em pixels de desenho: o conjunto (título, blocos dos times e a
	-- linha da recusa) é ampliado ou reduzido por inteiro para caber na tela
	SelectScreen = table.freeze({
		DisplayOrder = 12, -- acima do loadout (10) e abaixo do Settings (15)
		BackdropTransparency = 0.75,
		-- Pixels de tela livres de cada lado do conjunto: à esquerda fica a coluna dos botões de menu
		SideReserve = 52,
		Margin = 4, -- pixels de tela até o placar do topo e o pé
		ScreenFraction = Vector2.new(0.85, 0.85), -- quanto da área abaixo do placar o conjunto ocupa nas telas grandes
		Gap = 16, -- entre os blocos dos times
		Title = "CHOOSE YOUR TEAM",
		TitleSize = Vector2.new(340, 44),
		TitleTextSize = 23,
		TitleBorderThickness = 3,
		TitleGap = 10, -- do título até os blocos
		-- A recusa de uma escolha, abaixo dos blocos
		MessageGap = 6,
		MessageHeight = 20,
		MessageTextSize = 14,
		MessageStrokeTransparency = 0.4, -- o texto fica direto sobre o jogo

		-- Bloco de um time, que é o botão inteiro. As distâncias "Top" saem do alto do bloco
		Tile = table.freeze({
			Size = Vector2.new(238, 270),
			BorderThickness = 3,
			BorderColor = Color3.new(1, 1, 1),
			FullColor = Color3.fromRGB(74, 80, 99), -- do bloco do time que não aceita a escolha
			-- Bandeira desenhada por código: o mastro e o pano em degraus, com a ponta para a direita
			FlagTop = 20,
			PoleSize = Vector2.new(5, 54),
			ClothSize = Vector2.new(35, 25),
			ClothTop = 2, -- do alto do mastro
			ClothRows = 5,
			FlagColor = Color3.fromRGB(240, 240, 240),
			FullFlagTransparency = 0.5,
			NameTop = 82,
			NameHeight = 44,
			NameTextSize = 43,
			PlayersText = "PLAYERS {count}/{max}",
			PlayersTop = 126,
			LineHeight = 16, -- das linhas de jogadores e de capturas
			LineTextSize = 13,
			PipsTop = 146,
			PipsHeight = 10,
			PipsInset = 19,
			PipColor = Color3.new(1, 1, 1),
			FlagsText = "FLAGS {count}/{limit}",
			FlagsTop = 164,
			-- Faixa do pé: chama para entrar ou avisa que o time está cheio
			JoinText = "JOIN {team}",
			JoinInset = 13,
			JoinHeight = 52,
			JoinTextSize = 20,
			FullText = "TEAM IS FULL",
			FullTextSize = 13,
			-- Selo sobre a bandeira do time cheio
			LockedText = "FULL",
			BadgeSize = Vector2.new(100, 30),
			BadgeTop = 33,
			BadgeTextSize = 23,
		}),
	}),
	-- Volta elíptica em torno do centro do mapa, por dentro das colinas
	OverviewCamera = table.freeze({
		Radius = Vector2.new(110, 250), -- em X e em Z, studs
		Height = 95,
		LookAt = Vector3.new(0, 10, 0),
		LapDuration = 120, -- segundos por volta
	}),
	-- Só o contorno, bem suave, na cor forte do time, através das paredes (valores iniciais)
	AllyHighlight = table.freeze({
		OutlineTransparency = 0.85,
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
