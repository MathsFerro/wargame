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
	MenuOrder: number, -- posição entre as armas do mesmo slot na tela de loadout
	SoundName: string?, -- pasta dos sons em ReplicatedStorage.Sounds; sem ela, não há som
	BodyDamage: number,
	HeadDamage: number,
	BlockDamage: number, -- o bônus de cabeça não vale para blocos
	FireRate: number, -- tiros por segundo
	MagazineSize: number,
	ReloadDuration: number,
	-- Até o fim audível do <Nome>Reload na velocidade original; o client acelera o som para que
	-- termine junto com ReloadDuration
	ReloadSoundLength: number?,
	Range: number,
	DrawDuration: number, -- tempo de saque: após a arma aparecer, ainda não atira
	-- Velocidade de andar mirando. Sem ela a arma não mira, no server e no client;
	-- com ela, o item precisa do bloco Aim no ViewModelConfig
	AimWalkSpeed: number?,
	-- Desvio do tiro, em graus, como raio do cone em volta da direção pedida (ver Spread)
	WalkSpread: number, -- andando ou correndo
	AirSpread: number, -- no ar; substitui o de andar
	BloomPerShot: number, -- soma a cada tiro da rajada
	MaxBloom: number, -- teto da rajada
}

local RIFLE: Weapon = {
	Id = "Rifle",
	DisplayName = "Rifle",
	Slot = "Primary",
	MenuOrder = 1,
	SoundName = "M4A1",
	BodyDamage = 12.75,
	HeadDamage = 25.5,
	BlockDamage = 25,
	FireRate = 7,
	MagazineSize = 30,
	ReloadDuration = 3,
	ReloadSoundLength = 3.6,
	Range = 300,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local AK47: Weapon = {
	Id = "AK47",
	DisplayName = "AK47",
	Slot = "Primary",
	MenuOrder = 2,
	SoundName = "AK47",
	BodyDamage = 16.5,
	HeadDamage = 33,
	BlockDamage = 25,
	FireRate = 6.5,
	MagazineSize = 30,
	ReloadDuration = 1.7,
	ReloadSoundLength = 2,
	Range = 300,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	WalkSpread = 1.2,
	AirSpread = 2.4,
	BloomPerShot = 0.25,
	MaxBloom = 2,
}

local PISTOL: Weapon = {
	Id = "Pistol",
	DisplayName = "Pistol",
	Slot = "Secondary",
	MenuOrder = 1,
	BodyDamage = 18.75,
	HeadDamage = 37.5,
	BlockDamage = 25,
	FireRate = 4,
	MagazineSize = 12,
	ReloadDuration = 1.2,
	Range = 300,
	DrawDuration = 0.25,
	AimWalkSpeed = 12,
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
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

	-- Arma entregue em cada slot
	DefaultLoadout = table.freeze({
		Primary = RIFLE.Id,
		Secondary = PISTOL.Id,
	}),

	-- Precisão, igual para todas as armas. Ângulos em graus
	Spread = table.freeze({
		IsEnabled = false, -- desligado: crosshair fixo e todo tiro no centro
		AimWalkScale = 0.15, -- quanto sobra do desvio de andar ao mirar
		AimAirScale = 0.5, -- o mesmo para o desvio no ar
		AimBloomScale = 0.5, -- o mesmo para o desvio da rajada
		MaxAngle = 3, -- teto do desvio total
		RecoveryDelay = 0.05, -- depois do intervalo entre tiros, até a rajada começar a recuar
		RecoveryDuration = 0.4, -- do máximo da rajada até zero
		MinMovingSpeed = 2, -- velocidade horizontal que já conta como andando, em studs/s
	}),

	-- Tolerâncias do server, iguais para todas as armas
	Server = table.freeze({
		MaxOriginDistance = 6, -- da cabeça do atirador, para cobrir o atraso de rede
		FireRateTolerance = 0.1, -- adiantamento aceito em um tiro
		DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
		DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
		MinReloadCancelInterval = 0.2, -- entre dois cancelamentos de recarga
		MinAimInterval = 0.1, -- entre dois pedidos para começar a mirar
	}),
}

return table.freeze(WeaponConfig)
