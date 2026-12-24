--!strict
-- Sons das armas. Os arquivos são montados no Studio, em ReplicatedStorage.Sounds.<SoundName>,
-- com o nome <SoundName><tipo> (ex.: Sounds.M4A1.M4A1Shoot). O SoundName vem do WeaponConfig,
-- e o volume é o do próprio Sound. Distâncias em studs.

export type Kind = "Equip" | "Shoot" | "Reload"

export type Settings = {
	MinDistance: number, -- até aqui o som chega com o volume cheio
	MaxDistance: number, -- daqui em diante não se ouve
	Voices: number, -- cópias por personagem, para um disparo não cortar o anterior
}

local KINDS: { [Kind]: Settings } = {
	Equip = table.freeze({ MinDistance = 5, MaxDistance = 40, Voices = 1 }),
	Shoot = table.freeze({ MinDistance = 15, MaxDistance = 250, Voices = 5 }),
	Reload = table.freeze({ MinDistance = 5, MaxDistance = 40, Voices = 1 }),
}

return table.freeze({
	Kinds = table.freeze(KINDS),
})
