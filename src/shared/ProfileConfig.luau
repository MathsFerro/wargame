--!strict
-- Aba de Profile: cartões, textos, medidas, limite de pedidos e o formato do que o server envia.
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

export type CardId =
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

export type Card = { Id: CardId, Label: string }

-- Na ordem da grade, da esquerda para a direita e de cima para baixo
local CARDS: { Card } = {
	{ Id = "Kills", Label = "KILLS" },
	{ Id = "Deaths", Label = "DEATHS" },
	{ Id = "KillDeathRatio", Label = "K/D" },
	{ Id = "Headshots", Label = "HEADSHOTS" },
	{ Id = "BestKillStreak", Label = "BEST STREAK" },
	{ Id = "Assists", Label = "ASSISTS" },
	{ Id = "BestWeapon", Label = "BEST WEAPON" },
	{ Id = "Wins", Label = "WINS" },
	{ Id = "FlagsCaptured", Label = "FLAGS CAPTURED" },
	{ Id = "BlocksPlaced", Label = "BLOCKS PLACED" },
	{ Id = "BlocksDestroyed", Label = "BLOCKS DESTROYED" },
	{ Id = "PlayTime", Label = "PLAY TIME" },
}

for _, card in CARDS do
	table.freeze(card)
end

local ProfileConfig = {
	Cards = table.freeze(CARDS),
	RateLimit = table.freeze({ Burst = 8, RefillPerSecond = 2 }),

	LoadingText = "Loading...",
	UnavailableText = "Profile is not available right now",
	LevelText = "LEVEL {level}",
	NoWeaponText = "-",

	Panel = table.freeze({
		Columns = 6,
		Gap = 8,
		MaxHeight = 280, -- em telas altas, os cartões não esticam além disto
		StatusTextSize = 22,

		LevelBandHeight = 44,
		LevelWidth = 96,
		LevelTextSize = 22,
		XpTextWidth = 150,
		XpTextSize = 17,
		BarHeight = 14,
		BandPadding = 10,

		CardPadding = 4,
		LabelHeight = 30, -- cabe um rótulo em duas linhas
		LabelTextSize = 13,
		ValueMaxTextSize = 28,
	}),
}

return table.freeze(ProfileConfig)
