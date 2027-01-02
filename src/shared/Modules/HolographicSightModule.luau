--!strict
-- Peças de uma mira holográfica (suporte, janela e retículo vermelho), no formato das peças do
-- ViewModelConfig. Só visual: a arma que a usa mira pelo centro do retículo (Aim.ReticlePart).

export type PartSpec = {
	Name: string,
	Size: Vector3,
	Offset: CFrame, -- posição e giro da peça a partir da mão
	Color: Color3,
	Material: Enum.Material?, -- sem ele, SmoothPlastic
	Shape: Enum.PartType?, -- sem ele, bloco
	-- Chave da malha no ItemMeshConfig ("<Item>/<Peça>"). Sem ele, a peça é um bloco
	Mesh: string?,
	IsViewModelOnly: boolean?, -- fica fora da Tool que os outros veem
	-- Na Tool, a peça a que esta fica presa, para se mover junto com ela. Sem ele, a empunhadura
	AttachedTo: string?,
}

export type Mount = {
	Position: Vector3, -- centro da base, sobre o topo da arma
	BodyColor: Color3,
	FrameColor: Color3,
}

-- Altura do retículo acima do topo da arma
local RETICLE_HEIGHT = 0.32

local RETICLE_COLOR = Color3.fromRGB(255, 40, 40)
local RETICLE_RADIUS = 0.036
local RETICLE_THICKNESS = 0.005
local RETICLE_SEGMENTS = 12
local RETICLE_DOT = 0.009
local FRAME_DEPTH = 0.12
-- A parte de cima é fina, para não tampar o número de dano sobre o inimigo
local TOP_THICKNESS = 0.012
local TOP_DEPTH = 0.04
-- Tamanho da mira inteira; as medidas deste módulo são as da escala 1
local SCALE = 0.5

local HolographicSightModule = {
	-- O ponto central, que vai para o centro da tela na mira
	ReticlePartName = "ReticleDot",
}

local function createSpec(name: string, size: Vector3, offset: CFrame, color: Color3): PartSpec
	return { Name = name, Size = size, Offset = offset, Color = color }
end

-- Três degraus que sobem do topo da arma até a base da janela (0,2 de altura)
local function addBase(parts: { PartSpec }, mount: Mount)
	local origin = CFrame.new(mount.Position)
	local color = mount.BodyColor
	table.insert(
		parts,
		createSpec(
			"OpticRail",
			Vector3.new(0.18, 0.05, 0.5),
			origin * CFrame.new(0, 0.025, 0),
			color
		)
	)
	table.insert(
		parts,
		createSpec(
			"OpticMount",
			Vector3.new(0.2, 0.08, 0.34),
			origin * CFrame.new(0, 0.09, 0),
			color
		)
	)
	table.insert(
		parts,
		createSpec(
			"OpticBase",
			Vector3.new(0.28, 0.07, 0.3),
			origin * CFrame.new(0, 0.165, 0),
			mount.FrameColor
		)
	)
end

-- Um lado da janela: o montante, o reforço de baixo e o canto chanfrado
local function addSide(parts: { PartSpec }, mount: Mount, suffix: string, side: number)
	local origin = CFrame.new(mount.Position)
	local color = mount.FrameColor
	table.insert(
		parts,
		createSpec(
			"OpticPillar" .. suffix,
			Vector3.new(TOP_THICKNESS, 0.23, TOP_DEPTH),
			origin * CFrame.new(side * 0.106, 0.315, 0),
			color
		)
	)
	table.insert(
		parts,
		createSpec(
			"OpticFoot" .. suffix,
			Vector3.new(0.045, 0.13, FRAME_DEPTH + 0.03),
			origin * CFrame.new(side * 0.1225, 0.265, 0),
			mount.BodyColor
		)
	)
	table.insert(
		parts,
		createSpec(
			"OpticCorner" .. suffix,
			Vector3.new(0.033, TOP_THICKNESS, TOP_DEPTH),
			origin * CFrame.new(side * 0.099, 0.437, 0) * CFrame.Angles(0, 0, -side * math.rad(45)),
			color
		)
	)
end

local function addWindow(parts: { PartSpec }, mount: Mount)
	local origin = CFrame.new(mount.Position)
	local color = mount.FrameColor
	addSide(parts, mount, "Left", -1)
	addSide(parts, mount, "Right", 1)
	table.insert(
		parts,
		createSpec(
			"OpticTop",
			Vector3.new(0.18, TOP_THICKNESS, TOP_DEPTH),
			origin * CFrame.new(0, 0.446, 0),
			color
		)
	)
end

local function createReticlePart(name: string, size: Vector3, offset: CFrame): PartSpec
	local spec = createSpec(name, size, offset, RETICLE_COLOR)
	spec.Material = Enum.Material.Neon
	spec.IsViewModelOnly = true

	return spec
end

-- Ponto central e anel de segmentos retos
local function addReticle(parts: { PartSpec }, center: CFrame)
	local dotSize = Vector3.new(RETICLE_DOT, RETICLE_DOT, RETICLE_THICKNESS)
	table.insert(parts, createReticlePart(HolographicSightModule.ReticlePartName, dotSize, center))

	local step = 2 * math.pi / RETICLE_SEGMENTS
	local length = 2 * RETICLE_RADIUS * math.tan(step / 2)
	local size = Vector3.new(length, RETICLE_THICKNESS, RETICLE_THICKNESS)
	for index = 1, RETICLE_SEGMENTS do
		local offset = center * CFrame.Angles(0, 0, index * step) * CFrame.new(0, RETICLE_RADIUS, 0)
		table.insert(parts, createReticlePart("Reticle" .. index, size, offset))
	end
end

-- Encolhe a peça em volta de origin. Na mira inteira é a base, para continuar apoiada na arma
local function scaleSpec(spec: PartSpec, origin: Vector3, scale: number)
	spec.Size *= scale
	spec.Offset = spec.Offset.Rotation + origin + (spec.Offset.Position - origin) * scale
end

-- Acrescenta as peças da mira à lista de peças da arma
function HolographicSightModule.addParts(parts: { PartSpec }, mount: Mount)
	local first = #parts + 1
	addBase(parts, mount)
	addWindow(parts, mount)
	addReticle(parts, CFrame.new(mount.Position + Vector3.new(0, RETICLE_HEIGHT, 0)))
	for index = first, #parts do
		scaleSpec(parts[index], mount.Position, SCALE)
	end
end

-- Só o anel e o ponto vermelhos, para uma arma com a própria janela. scale 1 é o tamanho das
-- medidas deste módulo
function HolographicSightModule.addReticle(parts: { PartSpec }, center: Vector3, scale: number)
	local first = #parts + 1
	addReticle(parts, CFrame.new(center))
	for index = first, #parts do
		scaleSpec(parts[index], center, scale)
	end
end

-- Só o ponto vermelho, para uma arma com a própria janela. size é o lado dele, em studs
function HolographicSightModule.addDot(parts: { PartSpec }, center: Vector3, size: number)
	local dotSize = Vector3.new(size, size, RETICLE_THICKNESS)
	local offset = CFrame.new(center)
	table.insert(parts, createReticlePart(HolographicSightModule.ReticlePartName, dotSize, offset))
end

return table.freeze(HolographicSightModule)
