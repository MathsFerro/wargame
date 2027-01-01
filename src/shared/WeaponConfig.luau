--!strict
-- Catálogo de armas. O server é quem aplica; o client só usa para a mira, o gatilho e o contador.
-- Uma arma nova é uma entrada em Weapons, com a mesma chave no Id, no ViewModelConfig.Items
-- (peças na mão), no HeldPoseConfig.Poses (pose dos braços) e, se tiver ícone, no
-- KillFeedConfig.Weapons. Os sons vão no Studio, na pasta do SoundName (ver WeaponSoundConfig). Distâncias em studs e tempos em segundos.

export type Slot = "Primary" | "Secondary"

-- Dano cheio até StartDistance, caindo em linha reta até MinScale dele em EndDistance, e
-- MinScale dali em diante. Só vale para personagens
export type DamageFalloff = {
	StartDistance: number,
	EndDistance: number,
	MinScale: number, -- fração do dano que sobra, de 0 a 1
}

-- Tiro com vários projéteis em padrão fixo (ver ShotPatternModule): um no centro e os demais em
-- anel. Os danos da arma passam a ser por projétil
export type Pellets = {
	Count: number,
	RingAngle: number, -- graus entre o centro e o anel
}

-- Cada aperto do gatilho solta Count tiros na cadência da arma, e segurar repete as rajadas
export type Burst = {
	Count: number,
	Rate: number, -- rajadas por segundo, de um começo ao outro
}

-- Canos que precisam girar por completo antes do tiro. Durações em segundos (ver SpinModule)
export type Spin = {
	UpDuration: number, -- do repouso até poder atirar
	DownDuration: number, -- do giro completo até parar
	-- Sounds da pasta da arma em ReplicatedStorage.Sounds, ao começar e ao parar de girar
	UpSoundName: string,
	DownSoundName: string,
}

export type Weapon = {
	Id: string, -- também é o nome da Tool
	DisplayName: string,
	Category: string, -- classe da arma, em caixa alta, ao lado do nome na tela de loadout
	Slot: Slot,
	MenuOrder: number, -- desempate na tela de loadout entre armas do mesmo nível
	SoundName: string?, -- pasta dos sons em ReplicatedStorage.Sounds; sem ela, não há som
	BodyDamage: number,
	HeadDamage: number,
	BlockDamage: number, -- o bônus de cabeça não vale para blocos
	DamageFalloff: DamageFalloff?, -- sem ele, o dano não muda com a distância
	Pellets: Pellets?, -- sem ele, o tiro é um projétil só
	FireRate: number, -- tiros por segundo
	Burst: Burst?, -- sem ela, segurar o gatilho atira sem parar
	Spin: Spin?, -- sem ele, o tiro sai na hora
	MagazineSize: number,
	ReloadDuration: number,
	-- Recarga de uma bala por vez: ReloadDuration é o tempo de cada uma, e o gatilho a interrompe
	ReloadsPerShell: boolean?,
	-- Até o fim audível do <Nome>Reload na velocidade original; o client acelera o som para que
	-- termine junto com ReloadDuration
	ReloadSoundLength: number?,
	Range: number,
	DrawDuration: number, -- tempo de saque: após a arma aparecer, ainda não atira
	-- Velocidade de andar mirando. Sem ela a arma não mira, no server e no client;
	-- com ela, o item precisa do bloco Aim no ViewModelConfig
	AimWalkSpeed: number?,
	-- Velocidade máxima de andar com a arma na mão, mirando ou não. Com ela, não se corre
	HeldWalkSpeed: number?,
	-- Até onde se ouve o tiro. Sem ela, o alcance de todas as armas (ver WeaponSoundConfig)
	ShootSoundMaxDistance: number?,
	-- Para áudios de tiro longos: sem outro tiro neste tempo, em segundos, o som é cortado. Precisa
	-- ser maior que o intervalo entre tiros, com folga para o atraso da rede
	ShootSoundStopDelay: number?,
	-- Só quem atira vê o clarão e o rastro; o impacto e o som dele continuam para todos
	HidesShotFromOthers: boolean?,
	-- Desvio do tiro, em graus, como raio do cone em volta da direção pedida (ver Spread)
	WalkSpread: number, -- andando ou correndo
	AirSpread: number, -- no ar; substitui o de andar
	BloomPerShot: number, -- soma a cada tiro da rajada
	MaxBloom: number, -- teto da rajada
}

local MP5: Weapon = {
	Id = "MP5",
	DisplayName = "MP5",
	Category = "SMG",
	Slot = "Primary",
	MenuOrder = 1,
	SoundName = "MP5",
	BodyDamage = 8.55,
	HeadDamage = 17.1,
	BlockDamage = 10,
	DamageFalloff = table.freeze({ StartDistance = 60, EndDistance = 150, MinScale = 0.5 }),
	FireRate = 8.5,
	MagazineSize = 30,
	ReloadDuration = 1.6,
	Range = 1800,
	DrawDuration = 0.3,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos do rifle: a precisão da MP5 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local M870: Weapon = {
	Id = "M870",
	DisplayName = "M870",
	Category = "SHOTGUN",
	Slot = "Primary",
	MenuOrder = 3,
	SoundName = "M870",
	BodyDamage = 11,
	HeadDamage = 16.5,
	BlockDamage = 5,
	DamageFalloff = table.freeze({ StartDistance = 20, EndDistance = 60, MinScale = 0.25 }),
	Pellets = table.freeze({ Count = 8, RingAngle = 4 }),
	FireRate = 0.9,
	MagazineSize = 6,
	ReloadDuration = 0.5,
	ReloadsPerShell = true,
	Range = 100,
	DrawDuration = 0.4,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos do rifle: a precisão da M870 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local RIFLE: Weapon = {
	Id = "Rifle",
	DisplayName = "M4A1",
	Category = "ASSAULT RIFLE",
	Slot = "Primary",
	MenuOrder = 2,
	SoundName = "M4A1",
	BodyDamage = 11.475,
	HeadDamage = 22.95,
	BlockDamage = 15,
	FireRate = 7,
	MagazineSize = 30,
	ReloadDuration = 1.8,
	ReloadSoundLength = 3.6,
	Range = 1800,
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
	Category = "ASSAULT RIFLE",
	Slot = "Primary",
	MenuOrder = 4,
	SoundName = "AK47",
	BodyDamage = 14.85,
	HeadDamage = 29.7,
	BlockDamage = 15,
	FireRate = 6.5,
	MagazineSize = 30,
	ReloadDuration = 1.7,
	ReloadSoundLength = 2,
	Range = 1800,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	WalkSpread = 1.2,
	AirSpread = 2.4,
	BloomPerShot = 0.25,
	MaxBloom = 2,
}

local M249: Weapon = {
	Id = "M249",
	DisplayName = "M249",
	Category = "MACHINE GUN",
	Slot = "Primary",
	MenuOrder = 5,
	SoundName = "M249",
	BodyDamage = 10,
	HeadDamage = 20,
	BlockDamage = 15,
	FireRate = 8,
	MagazineSize = 100,
	ReloadDuration = 5,
	Range = 1800,
	DrawDuration = 0.6,
	AimWalkSpeed = 9,
	-- Provisórios, iguais aos do rifle: a precisão da M249 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local AWM: Weapon = {
	Id = "AWM",
	DisplayName = "AWM",
	Category = "SNIPER RIFLE",
	Slot = "Primary",
	MenuOrder = 6,
	SoundName = "AWM",
	BodyDamage = 75,
	HeadDamage = 150,
	BlockDamage = 40,
	FireRate = 0.6,
	MagazineSize = 5,
	ReloadDuration = 2.8,
	Range = 1800,
	DrawDuration = 0.6,
	AimWalkSpeed = 8,
	-- Provisórios, iguais aos do rifle: a precisão da AWM ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local KAR98K: Weapon = {
	Id = "Kar98k",
	DisplayName = "Kar98k",
	Category = "BOLT RIFLE",
	Slot = "Primary",
	MenuOrder = 7,
	SoundName = "Kar98k",
	BodyDamage = 55,
	HeadDamage = 110,
	BlockDamage = 40,
	FireRate = 0.8,
	MagazineSize = 5,
	ReloadDuration = 0.6,
	ReloadsPerShell = true,
	Range = 1800,
	DrawDuration = 0.5,
	AimWalkSpeed = 10,
	-- Provisórios, iguais aos do rifle: a precisão da Kar98k ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local M14: Weapon = {
	Id = "M14",
	DisplayName = "M14",
	Category = "RIFLE",
	Slot = "Primary",
	MenuOrder = 8,
	SoundName = "M14",
	BodyDamage = 24,
	HeadDamage = 48,
	BlockDamage = 20,
	FireRate = 3,
	MagazineSize = 15,
	ReloadDuration = 1.9,
	Range = 1800,
	DrawDuration = 0.4,
	AimWalkSpeed = 11,
	-- Provisórios, iguais aos do rifle: a precisão da M14 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local P90: Weapon = {
	Id = "P90",
	DisplayName = "P90",
	Category = "SMG",
	Slot = "Primary",
	MenuOrder = 9,
	SoundName = "P90",
	BodyDamage = 7.5,
	HeadDamage = 15,
	BlockDamage = 8,
	DamageFalloff = table.freeze({ StartDistance = 40, EndDistance = 100, MinScale = 0.5 }),
	FireRate = 10,
	MagazineSize = 50,
	ReloadDuration = 2.2,
	Range = 1800,
	DrawDuration = 0.3,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos do rifle: a precisão da P90 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local FAMAS: Weapon = {
	Id = "FAMAS",
	DisplayName = "FAMAS",
	Category = "BURST RIFLE",
	Slot = "Primary",
	MenuOrder = 10,
	SoundName = "FAMAS",
	BodyDamage = 13,
	HeadDamage = 26,
	BlockDamage = 15,
	FireRate = 12, -- dentro da rajada
	Burst = table.freeze({ Count = 3, Rate = 2.2 }),
	MagazineSize = 30,
	ReloadDuration = 1.9,
	Range = 1800,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos do rifle: a precisão da FAMAS ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local AA12: Weapon = {
	Id = "AA12",
	DisplayName = "AA-12",
	Category = "AUTO SHOTGUN",
	Slot = "Primary",
	MenuOrder = 11,
	SoundName = "AA12",
	BodyDamage = 5.5,
	HeadDamage = 8.25,
	BlockDamage = 4,
	DamageFalloff = table.freeze({ StartDistance = 25, EndDistance = 70, MinScale = 0.25 }),
	Pellets = table.freeze({ Count = 8, RingAngle = 5 }),
	FireRate = 2.5,
	MagazineSize = 8,
	ReloadDuration = 2.4,
	Range = 120,
	DrawDuration = 0.45,
	AimWalkSpeed = 11,
	-- Provisórios, iguais aos do rifle: a precisão da AA-12 ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local VSS: Weapon = {
	Id = "VSS",
	DisplayName = "VSS",
	Category = "SILENT RIFLE",
	Slot = "Primary",
	MenuOrder = 12,
	SoundName = "VSS",
	BodyDamage = 18,
	HeadDamage = 36,
	BlockDamage = 15,
	DamageFalloff = table.freeze({ StartDistance = 120, EndDistance = 250, MinScale = 0.6 }),
	FireRate = 5,
	MagazineSize = 15,
	ReloadDuration = 2,
	Range = 1800,
	DrawDuration = 0.4,
	AimWalkSpeed = 10,
	ShootSoundMaxDistance = 60,
	HidesShotFromOthers = true,
	-- Provisórios, iguais aos do rifle: a precisão da VSS ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local MINIGUN: Weapon = {
	Id = "Minigun",
	DisplayName = "Minigun",
	Category = "HEAVY GUN",
	Slot = "Primary",
	MenuOrder = 13,
	SoundName = "Minigun",
	BodyDamage = 9,
	HeadDamage = 18,
	BlockDamage = 15,
	DamageFalloff = table.freeze({ StartDistance = 80, EndDistance = 200, MinScale = 0.6 }),
	FireRate = 12,
	Spin = table.freeze({
		UpDuration = 0.8,
		DownDuration = 1.2,
		UpSoundName = "minigun_windup",
		DownSoundName = "minigun_windstop",
	}),
	ShootSoundStopDelay = 0.2,
	MagazineSize = 200,
	ReloadDuration = 7,
	Range = 1800,
	DrawDuration = 0.8,
	AimWalkSpeed = 10,
	HeldWalkSpeed = 10,
	-- Provisórios, iguais aos do rifle: a precisão da Minigun ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local VECTOR: Weapon = {
	Id = "Vector",
	DisplayName = "Vector",
	Category = "SMG",
	Slot = "Primary",
	MenuOrder = 14,
	SoundName = "Vector",
	BodyDamage = 6,
	HeadDamage = 12,
	BlockDamage = 6,
	DamageFalloff = table.freeze({ StartDistance = 25, EndDistance = 70, MinScale = 0.4 }),
	FireRate = 12,
	MagazineSize = 30,
	ReloadDuration = 1.5,
	Range = 1800,
	DrawDuration = 0.3,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos do rifle: a precisão da Vector ainda não foi definida
	WalkSpread = 1,
	AirSpread = 2,
	BloomPerShot = 0.15,
	MaxBloom = 1.5,
}

local PISTOL: Weapon = {
	Id = "Pistol",
	DisplayName = "Pistol",
	Category = "HANDGUN",
	Slot = "Secondary",
	MenuOrder = 1,
	BodyDamage = 13.359375,
	HeadDamage = 26.71875,
	BlockDamage = 15,
	FireRate = 4,
	MagazineSize = 12,
	ReloadDuration = 1.2,
	Range = 1800,
	DrawDuration = 0.25,
	AimWalkSpeed = 12,
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local GLOCK18: Weapon = {
	Id = "Glock18",
	DisplayName = "Glock 18",
	Category = "AUTO PISTOL",
	Slot = "Secondary",
	MenuOrder = 2,
	SoundName = "Glock18",
	BodyDamage = 6.5,
	HeadDamage = 13,
	BlockDamage = 6,
	DamageFalloff = table.freeze({ StartDistance = 30, EndDistance = 80, MinScale = 0.5 }),
	FireRate = 10,
	MagazineSize = 20,
	ReloadDuration = 1.5,
	Range = 1800,
	DrawDuration = 0.25,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local M1911: Weapon = {
	Id = "M1911",
	DisplayName = "M1911",
	Category = "PISTOL",
	Slot = "Secondary",
	MenuOrder = 3,
	SoundName = "M1911",
	BodyDamage = 18,
	HeadDamage = 36,
	BlockDamage = 15,
	FireRate = 3,
	MagazineSize = 7,
	ReloadDuration = 1.3,
	Range = 1800,
	DrawDuration = 0.25,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local MAUSER_C96: Weapon = {
	Id = "MauserC96",
	DisplayName = "Mauser C96",
	Category = "PISTOL",
	Slot = "Secondary",
	MenuOrder = 4,
	SoundName = "MauserC96",
	BodyDamage = 15,
	HeadDamage = 30,
	BlockDamage = 15,
	FireRate = 3.5,
	MagazineSize = 10,
	ReloadDuration = 1.8,
	Range = 1800,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local MK23: Weapon = {
	Id = "MK23",
	DisplayName = "MK23",
	Category = "SILENT PISTOL",
	Slot = "Secondary",
	MenuOrder = 5,
	SoundName = "MK23",
	BodyDamage = 12,
	HeadDamage = 24,
	BlockDamage = 15,
	FireRate = 4.5,
	MagazineSize = 12,
	ReloadDuration = 1.4,
	Range = 1800,
	DrawDuration = 0.3,
	AimWalkSpeed = 12,
	ShootSoundMaxDistance = 60,
	HidesShotFromOthers = true,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local REVOLVER: Weapon = {
	Id = "Revolver",
	DisplayName = "Revolver",
	Category = "MAGNUM",
	Slot = "Secondary",
	MenuOrder = 6,
	SoundName = "Revolver",
	BodyDamage = 45,
	HeadDamage = 90,
	BlockDamage = 30,
	DamageFalloff = table.freeze({ StartDistance = 80, EndDistance = 200, MinScale = 0.6 }),
	FireRate = 1.1,
	MagazineSize = 6,
	ReloadDuration = 0.45,
	ReloadsPerShell = true,
	Range = 1800,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local SAWED_OFF: Weapon = {
	Id = "SawedOff",
	DisplayName = "Sawed-Off",
	Category = "SHOTGUN",
	Slot = "Secondary",
	MenuOrder = 7,
	SoundName = "SawedOff",
	BodyDamage = 6,
	HeadDamage = 9,
	BlockDamage = 5,
	DamageFalloff = table.freeze({ StartDistance = 12, EndDistance = 35, MinScale = 0.2 }),
	Pellets = table.freeze({ Count = 8, RingAngle = 6 }),
	FireRate = 1.5,
	MagazineSize = 2,
	ReloadDuration = 1.8,
	Range = 60,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local DESERT_EAGLE: Weapon = {
	Id = "DesertEagle",
	DisplayName = "Desert Eagle",
	Category = "HEAVY PISTOL",
	Slot = "Secondary",
	MenuOrder = 8,
	SoundName = "DesertEagle",
	BodyDamage = 34,
	HeadDamage = 68,
	BlockDamage = 25,
	DamageFalloff = table.freeze({ StartDistance = 60, EndDistance = 150, MinScale = 0.6 }),
	FireRate = 1.7,
	MagazineSize = 7,
	ReloadDuration = 1.7,
	Range = 1800,
	DrawDuration = 0.35,
	AimWalkSpeed = 12,
	-- Provisórios, iguais aos da pistola: a precisão ainda não foi definida
	WalkSpread = 0.8,
	AirSpread = 1.6,
	BloomPerShot = 0.3,
	MaxBloom = 1.2,
}

local WEAPONS: { [string]: Weapon } = {
	[MP5.Id] = MP5,
	[M870.Id] = M870,
	[RIFLE.Id] = RIFLE,
	[AK47.Id] = AK47,
	[M249.Id] = M249,
	[AWM.Id] = AWM,
	[KAR98K.Id] = KAR98K,
	[M14.Id] = M14,
	[P90.Id] = P90,
	[FAMAS.Id] = FAMAS,
	[AA12.Id] = AA12,
	[VSS.Id] = VSS,
	[MINIGUN.Id] = MINIGUN,
	[VECTOR.Id] = VECTOR,
	[PISTOL.Id] = PISTOL,
	[GLOCK18.Id] = GLOCK18,
	[M1911.Id] = M1911,
	[MAUSER_C96.Id] = MAUSER_C96,
	[MK23.Id] = MK23,
	[REVOLVER.Id] = REVOLVER,
	[SAWED_OFF.Id] = SAWED_OFF,
	[DESERT_EAGLE.Id] = DESERT_EAGLE,
}

-- Congeladas à parte: o tipo somente leitura que o freeze retorna não cabe em Weapon
for _, weapon in WEAPONS do
	table.freeze(weapon)
end

local WeaponConfig = {
	Weapons = table.freeze(WEAPONS),

	-- Arma já marcada em cada slot (ver LoadoutConfig.DefaultLoadout)
	DefaultWeapons = table.freeze({
		Primary = MP5.Id,
		Secondary = PISTOL.Id,
	}),

	-- No personagem de quem gira os canos: o server avisa os outros, que só desenham e tocam o som
	SpinningAttribute = "IsWeaponSpinning",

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
		SpinTolerance = 0.1, -- adiantamento aceito no fim do giro dos canos
		MinReloadCancelInterval = 0.2, -- entre dois cancelamentos de recarga
		MinAimInterval = 0.1, -- entre dois pedidos para começar a mirar
		MinSpinPublishInterval = 0.1, -- entre dois avisos do giro aos outros jogadores
	}),
}

return table.freeze(WeaponConfig)
