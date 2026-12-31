--!strict
-- Sons das armas e da pá. Os das armas são montados no Studio, em ReplicatedStorage.Sounds.<SoundName>,
-- com o nome <SoundName><tipo> (ex.: Sounds.M4A1.M4A1Shoot). O SoundName vem do WeaponConfig.
-- O golpe da pá usa Sounds.<SwingSoundName>. O volume é o do próprio Sound. Distâncias em studs.

export type Kind = "Equip" | "Shoot" | "Reload" | "Spin" | "Swing"

export type Settings = {
	MinDistance: number, -- até aqui o som chega com o volume cheio
	-- Daqui em diante não se ouve. No tiro, a arma pode ter o próprio (ShootSoundMaxDistance)
	MaxDistance: number,
	Voices: number, -- cópias por personagem, para um disparo não cortar o anterior
	IsLooped: boolean?, -- repete até ser parado
}

local KINDS: { [Kind]: Settings } = {
	Equip = table.freeze({ MinDistance = 5, MaxDistance = 40, Voices = 1 }),
	Shoot = table.freeze({ MinDistance = 15, MaxDistance = 250, Voices = 5 }),
	Reload = table.freeze({ MinDistance = 5, MaxDistance = 40, Voices = 1 }),
	-- Canos girando, só na arma com Spin no WeaponConfig
	Spin = table.freeze({ MinDistance = 8, MaxDistance = 60, Voices = 1, IsLooped = true }),
	Swing = table.freeze({ MinDistance = 5, MaxDistance = 40, Voices = 2 }),
}

return table.freeze({
	Kinds = table.freeze(KINDS),
	-- Folga do server ao decidir quem recebe o som do tiro. Quem o ouve é a câmera: cobre a distância
	-- dela até o personagem e o atraso das posições de quem atira e de quem ouve
	ServerReachMargin = 40,
	SwingSoundName = "ShovelSound",
	-- Sons sem posição, em ReplicatedStorage.Sounds. Os de acerto, um só por acerto, são ouvidos
	-- só por quem atacou; o de dano, só por quem foi atingido
	HitSoundName = "HitmarkerSound",
	HeadshotSoundName = "HeadshotSound",
	EliminationSoundName = "EliminationSound",
	-- No lugar dos de corpo e cabeça enquanto o alvo tem escudo, e no golpe que o quebra
	ShieldHitSoundName = "ShieldHitSound",
	ShieldBrokenSoundName = "ShieldBrokenSound",
	DamageSoundName = "DamageSound",
	FlatSoundVoices = 4, -- cópias, para um som não cortar o anterior
	-- Segundos entre o disparo e o som do acerto, para o estouro do tiro não encobri-lo
	HitSoundDelay = 0.08,
})
