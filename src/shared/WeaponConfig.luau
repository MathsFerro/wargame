--!strict
-- Catálogo de armas. O server é quem aplica; o client só usa para a mira, o gatilho e o contador.
-- Uma arma nova é uma entrada em Weapons, com a mesma chave no Id, no ViewModelConfig.Items
-- (peças na mão), no HeldPoseConfig.Poses (pose dos braços) e, se tiver ícone, no
-- KillFeedConfig.Weapons. Os sons vão no Studio, na pasta do SoundName (ver WeaponSoundConfig). Distâncias em studs e tempos em segundos.

export type Slot = "Primary" | "Secondary"

-- Id da arma escolhida em cada slot
export type Loadout = { Primary: string, Secondary: string }

export type Weapon = {
	Id: string, -- também é o nome da Tool
	DisplayName: string,
	Slot: Slot,
	SoundName: string?, -- pasta dos sons em ReplicatedStorage.Sounds; sem ela, não há som
	BodyDamage: number,
	HeadDamage: number,
	BlockDamage: number, -- o bônus de cabeça não vale para blocos
	FireRate: number, -- tiros por segundo
	MagazineSize: number,
	ReloadDuration: number,
	Range: number,
	DrawDuration: number, -- tempo de saque: após a arma aparecer, ainda não atira
	-- Velocidade de andar mirando. Sem ela a arma não mira, no server e no client;
	-- com ela, o item precisa do bloco Aim no ViewModelConfig
	AimWalkSpeed: number?,
}

local RIFLE: Weapon = {
	Id = "Rifle",
	DisplayName = "Rifle",
	Slot = "Primary",
	SoundName = "M4A1",
	BodyDamage = 12.75,
	HeadDamage = 25.5,
	BlockDamage = 25,
	FireRate = 7,
	MagazineSize = 30,
	ReloadDuration = 2,
	Range = 300,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
}

local AK47: Weapon = {
	Id = "AK47",
	DisplayName = "AK47",
	Slot = "Primary",
	SoundName = "AK47",
	BodyDamage = 16.5,
	HeadDamage = 33,
	BlockDamage = 25,
	FireRate = 5.5,
	MagazineSize = 30,
	ReloadDuration = 2.4,
	Range = 300,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
}

local PISTOL: Weapon = {
	Id = "Pistol",
	DisplayName = "Pistol",
	Slot = "Secondary",
	BodyDamage = 18.75,
	HeadDamage = 37.5,
	BlockDamage = 25,
	FireRate = 4,
	MagazineSize = 12,
	ReloadDuration = 1.5,
	Range = 300,
	DrawDuration = 0.25,
	AimWalkSpeed = 12,
}

local WEAPONS: { [string]: Weapon } = {
	[RIFLE.Id] = RIFLE,
	[AK47.Id] = AK47,
	[PISTOL.Id] = PISTOL,
}

-- Congeladas à parte: o tipo somente leitura que o freeze retorna não cabe em Weapon
for _, weapon in WEAPONS do
	table.freeze(weapon)
end

local WeaponConfig = {
	Weapons = table.freeze(WEAPONS),

	-- Velocidade de andar do personagem, restaurada ao sair da mira
	NormalWalkSpeed = 16,

	-- Arma entregue em cada slot
	DefaultLoadout = table.freeze({
		Primary = RIFLE.Id,
		Secondary = PISTOL.Id,
	}),

	-- Tolerâncias do server, iguais para todas as armas
	Server = table.freeze({
		MaxOriginDistance = 6, -- da cabeça do atirador, para cobrir o atraso de rede
		FireRateTolerance = 0.1, -- adiantamento aceito em um tiro
		DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
		DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
		MinAimInterval = 0.1, -- entre dois pedidos para começar a mirar
	}),
}

return table.freeze(WeaponConfig)
