--!strict
-- Voo dos arremessáveis, o mesmo na linha, no projétil visual e no server, e o que no mundo faz
-- quicar ou serve de cobertura.

local CharacterLookupModule = require(script.Parent.CharacterLookupModule)
local ConstructionModule = require(script.Parent.ConstructionModule)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)
local LeanPoseModule = require(script.Parent.LeanPoseModule)
local ThrowableConfig = require(script.Parent.Parent.ThrowableConfig)

local FLIGHT = ThrowableConfig.Flight
-- Folga depois de um quique: o Spherecast ignora o que já encosta nele na partida
local CONTACT_GAP = 0.02
local FLOOR_NORMAL_Y = 0.7

export type State = { position: Vector3, velocity: Vector3 }

-- Reaproveitado. Nada aqui pausa a thread
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
local hasFilteredParts = false

local ThrowableTrajectoryModule = {}

-- Cenário, blocos e construções. Personagens, caixas e arame não são cobertura
local function isCover(part: BasePart): boolean
	if ConstructionModule.isPassable(part) or DeployableBoxModule.find(part) then
		return false
	end

	return part:IsA("Terrain") or part.CanCollide
end

-- A granada também quica nas caixas
local function isSolid(part: BasePart): boolean
	return isCover(part) or DeployableBoxModule.find(part) ~= nil
end

-- O primeiro obstáculo no caminho, ignorando personagens e o que isBlocking recusar. Sem radius,
-- é um raio. Sem closures: é chamada várias vezes por quadro
local function cast(
	origin: Vector3,
	displacement: Vector3,
	radius: number?,
	isBlocking: (part: BasePart) -> boolean
): RaycastResult?
	if hasFilteredParts then
		raycastParams.FilterDescendantsInstances = {}
		hasFilteredParts = false
	end

	while true do
		local result = if radius
			then workspace:Spherecast(origin, radius, displacement, raycastParams)
			else workspace:Raycast(origin, displacement, raycastParams)
		if not result then
			return nil
		end

		local part = result.Instance :: BasePart
		local _, character = CharacterLookupModule.findHumanoid(part)
		if not character and isBlocking(part) then
			return result
		end

		raycastParams:AddToFilter(character or part)
		hasFilteredParts = true
	end
end

function ThrowableTrajectoryModule.isCovered(from: Vector3, to: Vector3): boolean
	return cast(from, to - from, nil, isCover) ~= nil
end

local function sweep(origin: Vector3, displacement: Vector3): RaycastResult?
	return cast(origin, displacement, FLIGHT.Radius, isSolid)
end

-- Nada sólido no caminho da cabeça até o ponto, com a largura da granada: nascendo encostada, ela
-- atravessaria a parede. Deitado ou inclinado, a cabeça passa do corpo que colide, e o caminho é
-- conferido desde a raiz
function ThrowableTrajectoryModule.isOriginReachable(
	character: Model,
	head: BasePart,
	origin: Vector3
): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	local start = head.Position
	if LeanPoseModule.isHeadAwayFromBody(character) and root and root:IsA("BasePart") then
		start = root.Position
		if ThrowableTrajectoryModule.isCovered(start, head.Position) then
			return false
		end
	end

	return sweep(start, origin - start) == nil
end

-- A mão, ou a cabeça se houver algo no caminho até ela
function ThrowableTrajectoryModule.getOrigin(
	character: Model,
	head: BasePart,
	direction: Vector3
): Vector3
	local frame = CFrame.lookAlong(head.Position, direction)
	local hand = frame:PointToWorldSpace(Vector3.new(FLIGHT.HandRight, -FLIGHT.HandDown, 0))
	if ThrowableTrajectoryModule.isOriginReachable(character, head, hand) then
		return hand
	end

	return head.Position
end

function ThrowableTrajectoryModule.getVelocity(direction: Vector3): Vector3
	return direction * FLIGHT.Speed + Vector3.yAxis * FLIGHT.UpwardSpeed
end

local function bounce(velocity: Vector3, normal: Vector3): Vector3
	local into = normal * velocity:Dot(normal)
	local result = (velocity - into) * FLIGHT.Friction - into * FLIGHT.Restitution
	if normal.Y > FLOOR_NORMAL_Y and result.Magnitude < FLIGHT.RestSpeed then
		return Vector3.zero
	end

	return result
end

-- Avança um passo de FLIGHT.TimeStep. Retorna o novo estado e se bateu em algo
function ThrowableTrajectoryModule.step(state: State): (State, boolean)
	local velocity = state.velocity - Vector3.yAxis * FLIGHT.Gravity * FLIGHT.TimeStep
	local displacement = velocity * FLIGHT.TimeStep
	local result = sweep(state.position, displacement)
	if not result then
		return { position = state.position + displacement, velocity = velocity }, false
	end

	local center = state.position + displacement.Unit * result.Distance

	return {
		position = center + result.Normal * CONTACT_GAP,
		velocity = bounce(velocity, result.Normal),
	},
		true
end

return table.freeze(ThrowableTrajectoryModule)
