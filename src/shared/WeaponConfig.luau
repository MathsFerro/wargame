--!strict
-- Valores da pistola. O server é quem aplica; o client só usa para a cadência e o contador.
local WeaponConfig = {
	Id = "Pistol", -- usado pelo killfeed para escolher o ícone
	Damage = 25,
	HeadshotMultiplier = 2,
	BlockDamage = 25, -- 3 tiros por bloco; o bônus de cabeça não vale para blocos
	FireRate = 4, -- tiros por segundo
	MagazineSize = 12,
	ReloadDuration = 1.5,
	Range = 300,

	-- Tolerâncias do server
	MaxOriginDistance = 6, -- da cabeça do atirador, para cobrir o atraso de rede
	FireRateTolerance = 0.1, -- adiantamento aceito em um tiro, em segundos
	DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
}

return table.freeze(WeaponConfig)
