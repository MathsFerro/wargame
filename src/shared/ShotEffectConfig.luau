--!strict
-- Clarão, rastro e impacto dos tiros. Só visual e som: não mudam o resultado do tiro.
-- Distâncias em studs, tempos em segundos e velocidades em studs por segundo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

-- Onde a bala parou. "None" (céu ou peça invisível) e "Character" não têm impacto
export type Surface = "None" | "Character" | "Dirt" | "Hard"

-- Onde um projétil parou
export type ShotImpact = { EndPoint: Vector3, Normal: Vector3, Surface: Surface }

-- O que o client precisa para desenhar um tiro, com um impacto por projétil
export type ShotTrace = {
	WeaponId: string,
	Impacts: { ShotImpact },
	IsUnpredicted: boolean?, -- o tiro desviou, e quem atirou também precisa receber o efeito
}

export type ImpactStyle = {
	Color: Color3,
	Material: Enum.Material,
	PieceSize: number,
	Speed: number,
	SoundName: string,
}

local IMPACT_STYLES: { [string]: ImpactStyle } = {
	-- Poeira
	Dirt = table.freeze({
		Color = Color3.fromRGB(150, 116, 82),
		Material = Enum.Material.SmoothPlastic,
		PieceSize = 0.35,
		Speed = 8,
		SoundName = "ImpactDirt",
	}),
	-- Faísca
	Hard = table.freeze({
		Color = Color3.fromRGB(255, 190, 80),
		Material = Enum.Material.Neon,
		PieceSize = 0.18,
		Speed = 14,
		SoundName = "ImpactHard",
	}),
}

local DIRT_MATERIALS: { [Enum.Material]: boolean } = {
	[Enum.Material.Grass] = true,
	[Enum.Material.Ground] = true,
	[Enum.Material.Mud] = true,
	[Enum.Material.Sand] = true,
}

-- Pela rede, arma e superfície vão como a posição nestas listas
local NET_SURFACES: { Surface } = { "None", "Character", "Dirt", "Hard" }

-- Ordenada para o server e o client chegarem aos mesmos números
local netWeaponIds: { string } = {}
for weaponId in WeaponConfig.Weapons do
	table.insert(netWeaponIds, weaponId)
end
table.sort(netWeaponIds)

local ShotEffectConfig = {
	NetWeaponIds = table.freeze(netWeaponIds),
	NetSurfaces = table.freeze(NET_SURFACES),

	-- MaxActive é o teto de cada efeito na tela; o mais antigo é reciclado
	MuzzleFlash = table.freeze({
		Color = Color3.fromRGB(235, 200, 140),
		-- Duas pontas retas cruzadas em X, de frente para a câmera
		Size = 0.35, -- comprimento de cada ponta
		Thickness = 0.08,
		AimScale = 0.4, -- fração do tamanho mirando, para não cobrir a alça nem a massa
		Transparency = 0.4,
		Duration = 0.05,
		MaxDistance = 150, -- da câmera até a boca da arma
		MaxActive = 30,
	}),

	Tracer = table.freeze({
		NeutralColor = Color3.fromRGB(230, 230, 230), -- atirador sem time
		Length = 4,
		Thickness = 0.025,
		Transparency = 0.35,
		Speed = 600,
		MaxDistance = 300, -- da câmera até o ponto mais próximo do trajeto
		MaxActive = 40,
	}),

	Impact = table.freeze({
		Styles = table.freeze(IMPACT_STYLES),
		PieceCount = 4,
		Spread = 0.8, -- abertura em volta da normal; abaixo de 1, nada entra na superfície
		Gravity = 40,
		Duration = 0.3,
		MaxDistance = 150, -- da câmera até o ponto atingido
		MaxActive = 30,
	}),

	-- Arquivos montados no Studio, em ReplicatedStorage.Sounds.<FolderName>
	ImpactSound = table.freeze({
		FolderName = "Impacts",
		MinDistance = 8, -- até aqui, volume cheio
		MaxDistance = 60, -- daqui em diante, silêncio
		Voices = 12,
		MinInterval = 0.05, -- entre dois sons, para uma rajada não virar ruído
	}),

	-- Materiais tratados como terra, além dos blocos destrutíveis
	DirtMaterials = table.freeze(DIRT_MATERIALS),

	-- Folga do server, que mede a partir do personagem e não da câmera de cada um
	ServerReachMargin = 20,
}

return table.freeze(ShotEffectConfig)
