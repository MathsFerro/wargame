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

export type Section = { Title: string, Stats: { Stat } }

-- Na ordem da grade, da esquerda para a direita e de cima para baixo
local COMBAT: Section = {
	Title = "COMBAT",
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
		{ Id = "FlagsCaptured", Label = "FLAGS CAPTURED" },
		{ Id = "PlayTime", Label = "PLAY TIME" },
	},
}

local BUILD: Section = {
	Title = "BUILD",
	Stats = {
		{ Id = "BlocksPlaced", Label = "STRUCTURES BUILT" },
		{ Id = "BlocksDestroyed", Label = "BLOCKS DESTROYED" },
		{ Id = "BestWeapon", Label = "BEST WEAPON" },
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

	-- Cabe em 580x206, a área das colunas na menor tela; em telas altas, os blocos esticam
	Panel = table.freeze({
		Gap = 8, -- entre os blocos
		Padding = 8, -- dentro do cartão do jogador e nas laterais das listas
		StatusTextSize = 22,

		PlayerWidth = 150,
		TextGap = 4, -- entre a foto, os textos e a barra
		NameHeight = 22,
		NameTextSize = 22,
		LevelHeight = 20,
		LevelTextSize = 17,
		BarHeight = 10,
		XpHeight = 16,
		XpTextSize = 14,

		CombatHeightFraction = 0.53, -- o resto é das listas "Match" e "Build"
		CombatColumns = 3,
		TitleHeight = 20,
		TitleTextSize = 16,
		BodyPadding = 3, -- acima e abaixo do conteúdo de um bloco

		LabelHeight = 15,
		LabelTextSize = 13,
		ValueMaxTextSize = 30,
		CombatCellMaxHeight = 49, -- rótulo e número ficam juntos em telas altas

		RowTextSize = 14,
		RowNameFraction = 0.58, -- o resto da linha é do valor
		RowMaxHeight = 34,
	}),
}

return table.freeze(ProfileConfig)
