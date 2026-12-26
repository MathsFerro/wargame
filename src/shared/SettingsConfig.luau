--!strict
-- Settings do jogador: campos salvos, limites, salvamento e visual do menu.

-- Settings de outros tipos (como texto) entram ampliando este alias e a validação
export type Value = number
export type Settings = { [string]: Value }

export type Field = {
	Default: number,
	Min: number,
	Max: number,
	Step: number,
}

-- Volumes em porcentagem. 100 é o som do jogo sem ajuste
local VOLUME: Field = table.freeze({ Default = 100, Min = 0, Max = 100, Step = 1 })

local FIELDS: { [string]: Field } = {
	MusicVolume = VOLUME,
	SfxVolume = VOLUME,
}

return table.freeze({
	Fields = table.freeze(FIELDS),

	-- Nomes dos SoundGroups declarados no default.project.json
	SoundGroups = table.freeze({ Music = "Music", Sfx = "SFX" }),

	Storage = table.freeze({
		StoreName = "PlayerData",
		Version = 1,
		Attempts = 3,
		RetryDelay = 1, -- segundos, multiplicados pelo número da tentativa
		AutoSaveInterval = 120, -- segundos
	}),

	-- Pedidos que o server aceita de cada jogador: até Burst de uma vez, repostos por segundo
	RateLimit = table.freeze({ Burst = 5, RefillPerSecond = 1 }),
	-- Segundos entre envios do client; não pode ser menor que a reposição do server
	SendInterval = 1,

	Menu = table.freeze({
		ToggleKey = Enum.KeyCode.Y,
		DisplayOrder = 15, -- acima da tela de loadout (10) e abaixo do killfeed (20)
		MaxSize = Vector2.new(360, 240),
		HeaderHeight = 44,
		Gap = 4,
		ButtonSize = 44,
		CornerRadius = 8,
		HeaderColor = Color3.fromRGB(10, 10, 12),
		HeaderTransparency = 0.15,
		BodyColor = Color3.new(0, 0, 0),
		BodyTransparency = 0.4,
		TextColor = Color3.new(1, 1, 1),
		AccentColor = Color3.fromRGB(255, 205, 50),
	}),
})
