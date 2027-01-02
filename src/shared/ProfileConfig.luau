--!strict
-- Aba de Profile: estatísticas por seção, textos, medidas, limite de pedidos e o formato do que o server envia.
-- Medidas em pixels. As cores são as do UiConfig e do SettingsConfig.Menu.

export type Profile = {
	Level: number,
	XpInLevel: number,
	XpToNext: number,
	Kills: number,
	Deaths: number,
	Headshots: number,
	BestKillStreak: number,
	Assists: number,
	BestWeapon: string?, -- nome exibido; nil sem kills
	Wins: number,
	FlagsCaptured: number,
	BlocksPlaced: number,
	BlocksDestroyed: number,
	PlayTimeSeconds: number,
}

export type Response = { Success: boolean, Message: string, Profile: Profile? }

export type StatId =
	"Kills"
	| "Deaths"
	| "KillDeathRatio"
	| "Headshots"
	| "BestKillStreak"
	| "Assists"
	| "BestWeapon"
	| "Wins"
	| "FlagsCaptured"
	| "BlocksPlaced"
	| "BlocksDestroyed"
	| "PlayTime"

export type Stat = { Id: StatId, Label: string }

export type Section = { Title: string?, Stats: { Stat } } -- sem título, os blocos ficam soltos

-- Na ordem da grade, da esquerda para a direita e de cima para baixo
local COMBAT: Section = {
	Stats = {
		{ Id = "Kills", Label = "KILLS" },
		{ Id = "Deaths", Label = "DEATHS" },
		{ Id = "KillDeathRatio", Label = "K/D" },
		{ Id = "Headshots", Label = "HEADSHOTS" },
		{ Id = "Assists", Label = "ASSISTS" },
		{ Id = "BestKillStreak", Label = "BEST STREAK" },
	},
}

local MATCH: Section = {
	Title = "MATCH",
	Stats = {
		{ Id = "Wins", Label = "WINS" },
		{ Id = "FlagsCaptured", Label = "FLAGS" },
		{ Id = "PlayTime", Label = "PLAY TIME" },
	},
}

local BUILD: Section = {
	Title = "BUILD",
	Stats = {
		{ Id = "BlocksPlaced", Label = "STRUCTURES" },
		{ Id = "BlocksDestroyed", Label = "BLOCKS" },
		{ Id = "BestWeapon", Label = "BEST GUN" },
	},
}

for _, section in { COMBAT, MATCH, BUILD } do
	for _, stat in section.Stats do
		table.freeze(stat)
	end
	table.freeze(section.Stats)
	table.freeze(section)
end

local ProfileConfig = {
	Sections = table.freeze({ Combat = COMBAT, Match = MATCH, Build = BUILD }),
	RateLimit = table.freeze({ Burst = 8, RefillPerSecond = 2 }),

	LoadingText = "Loading...",
	UnavailableText = "Profile is not available right now",
	LevelText = "LEVEL {level}",
	NoWeaponText = "-",

	-- A foto do avatar, pelo UserId do próprio jogador
	AvatarImage = "rbxthumb://type=AvatarHeadShot&id={userId}&w=150&h=150",

	-- Medidas de desenho da área da aba na tela de loadout: o cartão do jogador à esquerda e, à
	-- direita, os seis blocos de combate em cima e as duas listas embaixo
	Panel = table.freeze({
		Gap = 6, -- entre os blocos
		Padding = 8, -- dentro do cartão do jogador
		StatusTextSize = 22,

		PlayerWidth = 188,
		PlayerBorderThickness = 3,
		AvatarSize = 64,
		TextGap = 4, -- entre a foto, os textos e a barra
		NameHeight = 18,
		NameTextSize = 14,
		LevelHeight = 18,
		LevelTextSize = 16,
		BarHeight = 8,
		XpHeight = 14,
		XpTextSize = 11,

		-- Blocos de combate: o número grande em cima e o rótulo embaixo
		StatColumns = 3,
		StatHeight = 48,
		ValueTop = 4,
		ValueHeight = 26,
		ValueMaxTextSize = 22,
		LabelHeight = 13,
		LabelTextSize = 11,

		-- Listas "Match" e "Build": título e uma linha por estatística
		ListInset = 6,
		ListTitleHeight = 14,
		ListTitleTextSize = 12,
		RowHeight = 28,
		RowGap = 3,
		RowPadding = 6, -- nas laterais de uma linha
		RowTextSize = 11,
		RowValueTextSize = 12,
		RowNameFraction = 0.55, -- o resto da linha é do valor
	}),
}

return table.freeze(ProfileConfig)
