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
	DrawDuration = 0.25, -- tempo de saque: após a arma aparecer, ainda não atira

	-- Tolerâncias do server
	MaxOriginDistance = 6, -- da cabeça do atirador, para cobrir o atraso de rede
	FireRateTolerance = 0.1, -- adiantamento aceito em um tiro, em segundos
	DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
	DrawTolerance = 0.05, -- adiantamento aceito no fim do saque, em segundos
}

return table.freeze(WeaponConfig)
