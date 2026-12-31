--!strict
-- Mira do martelo: onde um toque construiria agora e se valeria. Vale para o pedido e o fantasma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)

export type Target = {
	cframe: CFrame, -- o volume da peça, para o fantasma
	point: Vector3,
	yaw: number,
	snap: BasePart?, -- a peça em que se encaixa
	isValid: boolean, -- se o server aceitaria o lugar
}

type Aim = {
	character: Model,
	head: BasePart,
	construction: ConstructionConfig.Construction,
	yaw: number,
	held: BasePart?, -- o encaixe do frame anterior, que demora um pouco mais a soltar
}

-- RespectCanCollide atravessa acessórios
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local FEET_REACH = 6 -- do HumanoidRootPart para baixo
local FLOOR_NORMAL = 0.5 -- abaixo disso, a face mirada é uma parede ou um teto
-- Folga dentro do alcance, para o ponto preso nele não ser recusado pelo arredondamento
local RANGE_MARGIN = 0.05

local BlockTargeting = {}

local function getReach(aim: Aim, snap: BasePart?): ConstructionModule.SnapReach
	local isHeld = snap ~= nil and snap == aim.held
	local release = if isHeld then 1 else 0

	return {
		pull = BlockPlacementConfig.SnapPull + BlockPlacementConfig.SnapRelease * release,
		angle = BlockPlacementConfig.SnapAngle + BlockPlacementConfig.SnapAngleRelease * release,
		edge = BlockPlacementConfig.FloorEdgeReach + BlockPlacementConfig.SnapRelease * release,
	}
end

-- nil só quando o encaixe pedido ou a face não existe: sem os dois, há sempre um alvo
local function try(aim: Aim, point: Vector3, snap: BasePart?): Target?
	local cframe, problem = BlockPlacementModule.evaluate({
		character = aim.character,
		head = aim.head,
		construction = aim.construction,
		point = point,
		yaw = aim.yaw,
		target = snap,
		reach = getReach(aim, snap),
		maxDistance = BlockPlacementConfig.Range,
	})

	if not cframe then
		return nil
	end

	return {
		cframe = cframe,
		point = point,
		yaw = aim.yaw,
		snap = snap,
		isValid = problem == nil,
	}
end

-- O apoio sob um ponto no ar. Se ele ficar fora do alcance, o ponto se aproxima de quem constrói
local function findFloor(head: Vector3, position: Vector3): Vector3?
	local reach = BlockPlacementConfig.Range - RANGE_MARGIN

	for _ = 1, 2 do
		local result = workspace:Raycast(position, -Vector3.yAxis * reach * 2, raycastParams)
		if not result then
			return nil
		end
		-- O ponto já trazido para o alcance cai bem no limite, e o arredondamento pode passar dele
		if (result.Position - head).Magnitude <= reach + RANGE_MARGIN / 2 then
			return result.Position
		end

		local drop = head.Y - result.Position.Y
		local flat = Vector3.new(position.X - head.X, 0, position.Z - head.Z)
		if math.abs(drop) >= reach or flat.Magnitude == 0 then
			return nil
		end

		local distance = math.min(math.sqrt(reach ^ 2 - drop ^ 2), flat.Magnitude)
		position = Vector3.new(head.X, position.Y, head.Z) + flat.Unit * distance
	end

	return nil
end

-- Metade da largura da caixa na direção dada
local function getHalfExtent(cframe: CFrame, size: Vector3, direction: Vector3): number
	return (
		math.abs(cframe.RightVector:Dot(direction)) * size.X
		+ math.abs(cframe.UpVector:Dot(direction)) * size.Y
		+ math.abs(cframe.LookVector:Dot(direction)) * size.Z
	) / 2
end

-- Do ponto atingido até onde o centro da peça precisa ficar para ela não nascer metade dentro da
-- face. Numa construção vale a face do volume dela, que passa um pouco da peça atingida
local function getClearance(aim: Aim, hit: RaycastResult): number
	local frame = ConstructionModule.getCFrame(Vector3.zero, aim.yaw)
	local clearance = getHalfExtent(frame, aim.construction.Size, hit.Normal)
		+ BlockPlacementConfig.TouchTolerance
	local volume =
		ConstructionModule.findVolume(ConstructionModule.findRoot(hit.Instance :: BasePart))
	if not volume then
		return clearance
	end

	local face = (volume.cframe.Position - hit.Position):Dot(hit.Normal)
		+ getHalfExtent(volume.cframe, volume.size, hit.Normal)

	return clearance + math.max(face, 0)
end

-- Mirando longe ou no céu: o fim do alcance, na direção do olhar, ou o que houver antes dele
local function findFarPoint(aim: Aim, direction: Vector3): Vector3?
	local head = aim.head.Position
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude < 1e-3 then
		flat = ConstructionModule.getCFrame(Vector3.zero, aim.yaw).LookVector
	end

	local reach = flat.Unit * (BlockPlacementConfig.Range - RANGE_MARGIN)
	local blocker = workspace:Raycast(head, reach, raycastParams)
	local position = if blocker
		then blocker.Position + blocker.Normal * getClearance(aim, blocker)
		else head + reach

	return findFloor(head, position)
end

local function findGroundPoint(aim: Aim, direction: Vector3, hit: RaycastResult?): Vector3?
	local head = aim.head.Position
	if not hit or (hit.Position - head).Magnitude > BlockPlacementConfig.Range - RANGE_MARGIN then
		return findFarPoint(aim, direction)
	end

	if hit.Normal.Y >= FLOOR_NORMAL then
		return hit.Position
	end

	return findFloor(head, hit.Position + hit.Normal * getClearance(aim, hit))
end

-- Onde a peça ficaria sem encaixe: no ponto mirado ou, mirando longe, no céu ou de lado em uma
-- parede, no chão sob a mira, sem passar do alcance. Sem chão ali, fica no ar, na direção da mira
local function findFreePoint(aim: Aim, direction: Vector3, hit: RaycastResult?): Vector3
	local ground = findGroundPoint(aim, direction, hit)
	if ground then
		return ground
	end

	local head = aim.head.Position
	local reach = BlockPlacementConfig.Range - RANGE_MARGIN
	local offset = if hit
		then hit.Position + hit.Normal * getClearance(aim, hit) - head
		else direction * reach

	return if offset.Magnitude > reach then head + offset.Unit * reach else head + offset
end

-- A construção em que se está pisando, para continuar subindo sem precisar mirar nela
local function findFooting(character: Model): RaycastResult?
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local below = workspace:Raycast(root.Position, -Vector3.yAxis * FEET_REACH, raycastParams)

	return if below and ConstructionModule.isPiece(below.Instance :: BasePart) then below else nil
end

-- Encaixada na peça mirada; olhando para o vazio, na que está sob os pés
local function findAimed(aim: Aim, hit: RaycastResult?): Target?
	local aimed = hit or findFooting(aim.character)
	-- O server só aceita a peça principal como encaixe
	local root = if aimed then ConstructionModule.findRoot(aimed.Instance :: BasePart) else nil
	if not aimed or not root or not root:HasTag(ConstructionConfig.Tag) then
		return nil
	end
	-- Fora do alcance não há encaixe: o fantasma fica preso nele
	if (aimed.Position - aim.head.Position).Magnitude > BlockPlacementConfig.Range then
		return nil
	end

	local snapped = ConstructionModule.findAimSnap(
		aim.construction,
		root,
		aimed.Position,
		aim.yaw,
		getReach(aim, root)
	)

	return if snapped then try(aim, aimed.Position, root) else nil
end

-- A vizinha cuja ponta está mais perto. A do frame anterior tem preferência
local function findBeside(aim: Aim, point: Vector3): Target?
	local size = aim.construction.Size
	local free = ConstructionModule.getCFrame(point + Vector3.yAxis * size.Y / 2, aim.yaw)
	local search = (size.X + BlockPlacementConfig.SnapPull) * 2

	local best: BasePart? = nil
	local bestDistance = math.huge
	for _, part in workspace:GetPartBoundsInBox(free, Vector3.one * search) do
		local root = ConstructionModule.findRoot(part)
		if not root:HasTag(ConstructionConfig.Tag) then
			continue
		end

		local cframe, distance =
			ConstructionModule.findSideSnap(aim.construction, root, free, getReach(aim, root))
		local weight = if root == aim.held
			then distance - BlockPlacementConfig.SnapRelease
			else distance
		if cframe and weight < bestDistance then
			best, bestDistance = root, weight
		end
	end

	return if best then try(aim, point, best) else nil
end

-- A escada: na face mirada, que o encaixe procura a partir do ponto. Sem face, em pé no lugar mirado,
-- inválida, para o fantasma não sumir
local function findMounted(aim: Aim, direction: Vector3, hit: RaycastResult?): Target
	local mounted = if hit then try(aim, hit.Position, nil) else nil
	if mounted then
		return mounted
	end

	local point = findFreePoint(aim, direction, hit)
	local center = point + Vector3.yAxis * aim.construction.Size.Y / 2

	return {
		cframe = ConstructionModule.getCFrame(center, aim.yaw),
		point = point,
		yaw = aim.yaw,
		isValid = false,
	}
end

-- O primeiro lugar válido, nesta ordem: encaixada na peça mirada, ao lado de uma vizinha e solta
-- no ponto. Sem nenhum, o que se está mirando (a peça ou o ponto), inválido. Um chão mirado não passa
-- a vez, mesmo com a borda ocupada. nil sem quem construa
function BlockTargeting.find(
	character: Model,
	construction: ConstructionConfig.Construction,
	held: BasePart?
): Target?
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not camera or not head or not head:IsA("BasePart") then
		return nil
	end
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	-- O raio sai ao lado da cabeça, mas o alcance é contado dela
	local length = (start - head.Position).Magnitude + BlockPlacementConfig.Range
	raycastParams.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(start, direction * length, raycastParams)
	local _, yaw = camera.CFrame:ToEulerAnglesYXZ()
	local aim: Aim = {
		character = character,
		head = head,
		construction = construction,
		yaw = yaw,
		held = held,
	}

	if construction.NeedsFace then
		return findMounted(aim, direction, hit)
	end

	local aimed = findAimed(aim, hit)
	local isDecided = aimed ~= nil
		and (
			aimed.isValid
			or (aimed.snap ~= nil and ConstructionModule.isExclusiveSnap(aimed.snap))
		)
	if isDecided then
		return aimed
	end

	local point = findFreePoint(aim, direction, hit)
	local beside = findBeside(aim, point)
	if beside and beside.isValid then
		return beside
	end

	local loose = try(aim, point, nil)
	if loose and loose.isValid then
		return loose
	end

	return aimed or loose
end

return table.freeze(BlockTargeting)
