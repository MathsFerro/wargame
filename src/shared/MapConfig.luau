--!strict
-- Os mapas, a votação do próximo e a tela de loading. Tempos em segundos e medidas de tela em
-- pixels. Um mapa novo entra em Maps e em ServerStorage.<StorageFolderName>.<Id>, com o Folder
-- "Map" e o Model "DirtMound".

-- Image é a foto do mapa, em 16:9; vazia, a votação e o loading ficam com fundo liso
export type Map = { read Id: string, read Name: string, read Image: string }

-- A miniatura, e não "rbxassetid://": as fotos recém-enviadas não carregavam pelo ID direto no
-- client, e a miniatura sim. Ela vem num quadrado com faixas transparentes, que o Crop corta
local function toImage(assetId: number): string
	return `rbxthumb://type=Asset&id={assetId}&w=420&h=420`
end

local maps: { Map } = {
	table.freeze({ Id = "Trenches", Name = "Trenches", Image = toImage(81481921961102) }),
	table.freeze({ Id = "Canyon", Name = "Canyon", Image = toImage(127666180072229) }),
	table.freeze({ Id = "Forest", Name = "Forest", Image = toImage(120419583428524) }),
	table.freeze({ Id = "Bridge", Name = "Bridge", Image = "" }),
}

local MapConfig = {
	Maps = table.freeze(maps),
	PlaceMapId = "Trenches", -- o que está salvo direto no Workspace do place
	-- O da primeira partida nos testes do Studio, no lugar do sorteio; nil sorteia. Não vale no jogo
	-- publicado
	StudioMapId = "Bridge" :: string?,
	StorageFolderName = "Maps", -- em ServerStorage, os demais
	FolderName = "Map", -- o cenário fixo; a terra é o BlockConfig.Mound.ModelName

	LoadingDuration = 3, -- mínimo na tela antes da partida seguinte
	SwapDelay = 0.5, -- espera para a tela cobrir o jogo antes de o mapa ser trocado

	VoteOptionCount = 3, -- os cartões precisam caber em MatchConfig.Screen.WindowSize
	VoteRateLimit = table.freeze({ Burst = 8, RefillPerSecond = 4 }),

	-- Atributos do Workspace, escritos pelo server
	VoteOptionsAttribute = "MapVoteOptions", -- ids separados por vírgula; ausente fora da votação
	VoteCountAttributePrefix = "MapVotes_", -- seguido do id
	LoadingAttribute = "LoadingMapId", -- presente enquanto a tela de loading vale
	LoadingEndsAtAttribute = "LoadingEndsAt", -- no relógio do server (GetServerTimeNow)
	-- No cenário e na terra de cada mapa, para o client saber se o novo já chegou
	MapIdAttribute = "MapId",

	Vote = table.freeze({
		Title = "VOTE NEXT MAP",
		CountdownText = "Next match starts in {seconds}",
		CountText = "VOTES: {count}",
		SelectedMark = "✔ ",
		Height = 132, -- acrescentada à janela de resultado
		TitleHeight = 20,
		CardSize = Vector2.new(140, 72),
		CardGap = 8,
		CardTop = 24,
		CountdownTop = 102,
		-- Véu sobre a foto, para o nome e os votos continuarem legíveis
		VeilTransparency = 0.45,
		TextStrokeTransparency = 0.4,
		CountdownHeight = 22,
		SelectedThickness = 3,
		TitleTextSize = 16,
		NameTextSize = 18,
		CountTextSize = 16,
		CountdownTextSize = 15,
	}),

	Loading = table.freeze({
		DisplayOrder = 30, -- acima de tudo, inclusive dos botões do topo (26)
		Text = "LOADING MAP",
		TextSize = 22,
		NameTextSize = 56,
		TextHeight = 30,
		NameHeight = 70,
		VeilTransparency = 0.45,
		TextStrokeTransparency = 0.4,

		BarSize = Vector2.new(320, 18),
		BarOffset = 62, -- do centro da tela ao topo da barra
		BarColors = table.freeze({
			Top = Color3.fromRGB(255, 220, 80),
			Bottom = Color3.fromRGB(240, 170, 20),
		}),
		FullHold = 0.3, -- quanto antes do fim a barra chega a 100%
		UnreadyCap = 0.9, -- até onde ela vai enquanto o mapa novo não chegou ao client
		FillRate = 1.5, -- avanço máximo por segundo, em barras inteiras
	}),
}

return table.freeze(MapConfig)
