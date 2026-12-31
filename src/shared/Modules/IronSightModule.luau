--!strict
-- Miras de ferro que mais de uma arma usa: a alça de abertura (um aro perto do olho) e a massa
-- entre duas abas. As peças existem só na 1ª pessoa: vistas de longe elas somem, e a arma na mão
-- dos outros tem limite de peças. A base de cada mira é da própria arma.

local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- Massa: um poste fino com a ponta na linha de mira, entre duas abas que passam dela
export type GuardedPost = {
	Tip: Vector3, -- meio da ponta do poste
	BaseTop: number, -- altura de onde o poste e as abas saem
	PostWidth: number,
	EarSpread: number, -- do poste até o centro da base de cada aba
	EarRise: number, -- quanto as abas passam da ponta
	EarRoll: number, -- quanto se abrem para fora, em graus
}

local POST_DEPTH = 0.04
local EAR_THICKNESS = 0.02
local EAR_DEPTH = 0.06

-- Metade do octógono fica de cada lado: os segmentos 2 e 6 são os do meio da esquerda e da direita.
-- A mira alinha pela média do topo deles, que é o centro do aro. Um nome começado por "SightRing"
-- seria dispensado do modelo no chão (ver DroppedWeaponConfig)
local APERTURE_SIDES = 8
local APERTURE_NAMES: { [number]: string } = { [2] = "RearSightLeft", [6] = "RearSightRight" }

local IronSightModule = {}

local function addViewModelPart(
	parts: { WeaponPartModule.PartSpec },
	spec: WeaponPartModule.PartSpec
)
	spec.IsViewModelOnly = true
	table.insert(parts, spec)
end

function IronSightModule.addAperture(
	parts: { WeaponPartModule.PartSpec },
	center: Vector3,
	innerRadius: number,
	outerRadius: number
)
	local ring: WeaponPartModule.Ring = {
		Sides = APERTURE_SIDES,
		InnerRadius = innerRadius,
		OuterRadius = outerRadius,
		Depth = 0.04,
	}
	for index = 0, APERTURE_SIDES - 1 do
		local name = APERTURE_NAMES[index] or `RearSightRing{index}`
		addViewModelPart(parts, WeaponPartModule.createRingSegment(name, ring, center, index))
	end
end

-- side é -1 na aba esquerda e 1 na direita
local function createEar(name: string, post: GuardedPost, side: number): WeaponPartModule.PartSpec
	local height = post.Tip.Y + post.EarRise - post.BaseTop
	local offset = CFrame.new(post.Tip.X + side * post.EarSpread, post.BaseTop, post.Tip.Z)
		* CFrame.Angles(0, 0, -side * math.rad(post.EarRoll))
		* CFrame.new(0, height / 2, 0)

	return {
		Name = name,
		Size = Vector3.new(EAR_THICKNESS, height, EAR_DEPTH),
		Offset = offset,
		Color = WeaponPartModule.DarkMetal,
	}
end

function IronSightModule.addGuardedPost(parts: { WeaponPartModule.PartSpec }, post: GuardedPost)
	local height = post.Tip.Y - post.BaseTop
	addViewModelPart(
		parts,
		WeaponPartModule.create(
			"FrontSight",
			WeaponPartModule.DarkMetal,
			Vector3.new(post.PostWidth, height, POST_DEPTH),
			post.Tip - Vector3.new(0, height / 2, 0)
		)
	)
	addViewModelPart(parts, createEar("FrontSightEarLeft", post, -1))
	addViewModelPart(parts, createEar("FrontSightEarRight", post, 1))
end

return table.freeze(IronSightModule)
