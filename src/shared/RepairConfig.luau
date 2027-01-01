--!strict
-- Reparo das construções prontas com o martelo. O server é quem cura; o client usa para o ritmo, a
-- barra e os efeitos. O alcance, o intervalo entre os hits e os sons são os da obra
-- (ConstructionSiteConfig). Distâncias em studs e tempos em segundos.

local ConstructionSiteConfig = require(script.Parent.ConstructionSiteConfig)

local RepairConfig = {
	HealRatio = 0.02, -- da vida máxima, por hit
	DamagePause = 2, -- sem reparo depois de cada dano na peça

	-- Na peça: quantos hits de reparo já recebeu. É o que separa o reparo da regeneração no client
	CountAttribute = "RepairCount",
	-- No personagem: se o server aceitou o reparo. Fora do SprintBlockModule, porque reparar não
	-- impede a corrida
	RepairingAttribute = "IsRepairing",

	-- Mira
	AimDistance = 24, -- do olho até a peça; o alcance de verdade é conferido à parte
	-- Entre dois avisos de começo: o limite do server é o mesmo da obra, e varrer várias peças com a
	-- mira não pode gastá-lo
	MinStartInterval = 0.2,
	-- Sem a peça na mira por menos que isto, ainda conta como reparando: o fantasma não oscila na borda
	ReleaseDelay = 0.1,

	KnockStrength = 0.4, -- do tranco de um golpe que causa dano (ver SkipsRepairKnock no catálogo)

	-- O fundo, o martelo e as medidas são os da barra da obra
	Bar = table.freeze({
		FillColor = ConstructionSiteConfig.ProgressBar.FillColor,
		PausedColor = Color3.fromRGB(150, 150, 158),
		MaxActive = 12, -- as mais próximas da câmera
		RefreshInterval = 0.2, -- entre duas escolhas de quais peças têm barra
		CoverCheckInterval = 0.1, -- entre dois raios que veem se algo tampa a peça
		SurfaceGap = 0.3, -- da peça até a barra, na direção da câmera
		MinCameraDepth = 0.5, -- de muito perto, para a barra não passar da câmera
	}),
}

return table.freeze(RepairConfig)
