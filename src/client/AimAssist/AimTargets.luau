--!strict
-- Os inimigos na mira do jogador: vivos, visíveis, no alcance e sem proteção ao nascer. Os filtros
-- baratos vêm antes, e só o que passa por eles gasta raio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

-- As peças do R6 que se veem. A raiz invisível não conta
local BODY_PARTS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
-- Do centro do corpo até a ponta mais distante, para descartar cedo quem está longe da mira
local BODY_REACH = 6
-- Encolhe cada peça, para o ponto mirado não cair sobre o chão em que ela encosta
local SURFACE_INSET = Vector3.one * 0.05
-- Mais perto que isto o ponto não tem direção
local MIN_DISTANCE = 0.001

export type Aim = {
	character: Model, -- de quem mira
	teamName: string, -- de quem mira
	origin: Vector3,
	direction: Vector3, -- unitária
	maxDistance: number,
}

export type Target = {
	character: Model,
	point: Vector3, -- do corpo, o mais perto da mira
}

type Candidate = { character: Model, point: Vector3, angle: number }

local AimTargets = {}

local function isEligible(aim: Aim, character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil
		and humanoid.Health > 0
		and character:IsDescendantOf(workspace)
		and not character:FindFirstChildOfClass("ForceField")
		and CharacterLookupModule.getTeamName(character) ~= aim.teamName
end

local function isNearAim(aim: Aim, character: Model, maxAngle: number): boolean
	local offset = character:GetPivot().Position - aim.origin
	local along = offset:Dot(aim.direction)
	-- Sem descartar quem está colado: o centro do corpo pode ficar atrás da mira
	if along < -BODY_REACH or offset.Magnitude > aim.maxDistance + BODY_REACH then
		return false
	end

	local reach = BODY_REACH + math.max(along, 0) * math.tan(maxAngle)

	return (offset - aim.direction * along).Magnitude <= reach
end

local function findEnemiesNearAim(aim: Aim, maxAngle: number): { Model }
	local enemies: { Model } = {}
	for _, character in CharacterLookupModule.findAll() do
		if
			character ~= aim.character
			and isNearAim(aim, character, maxAngle)
			and isEligible(aim, character)
		then
			table.insert(enemies, character)
		end
	end

	return enemies
end

-- O ponto da peça mais perto da linha da mira
local function findAimedPoint(aim: Aim, part: BasePart): Vector3
	local along = math.max((part.Position - aim.origin):Dot(aim.direction), 0)
	local onRay = part.CFrame:PointToObjectSpace(aim.origin + aim.direction * along)
	local half = (part.Size / 2 - SURFACE_INSET):Max(Vector3.zero)

	return part.CFrame:PointToWorldSpace(onRay:Max(-half):Min(half))
end

local function addCandidates(
	candidates: { Candidate },
	aim: Aim,
	character: Model,
	maxAngle: number
)
	for _, name in BODY_PARTS do
		local part = character:FindFirstChild(name)
		if not part or not part:IsA("BasePart") then
			continue
		end

		local point = findAimedPoint(aim, part)
		local offset = point - aim.origin
		if offset.Magnitude < MIN_DISTANCE or offset.Magnitude > aim.maxDistance then
			continue
		end

		local angle = math.acos(math.clamp(offset.Unit:Dot(aim.direction), -1, 1))
		if angle <= maxAngle then
			table.insert(candidates, { character = character, point = point, angle = angle })
		end
	end
end

-- O personagem que a bala acertaria no trajeto, sem fumaça no caminho
local function castCharacter(aim: Aim, displacement: Vector3): Model?
	local result = ShotRayModule.cast(aim.character, aim.origin, displacement)
	if not result then
		return nil
	end

	local _, character = CharacterLookupModule.findHumanoid(result.Instance)
	-- A bola de fumaça não bloqueia raios, então é conferida pela geometria
	if not character or SmokeVolumeModule.isSegmentBlocked(aim.origin, result.Position) then
		return nil
	end

	return character
end

-- O inimigo que um tiro no centro da mira acertaria agora
function AimTargets.findCentered(aim: Aim): Model?
	local enemies = findEnemiesNearAim(aim, 0)
	if #enemies == 0 then
		return nil
	end

	local character = castCharacter(aim, aim.direction * aim.maxDistance)

	return if character and table.find(enemies, character) then character else nil
end

-- O inimigo com o ponto visível mais perto da mira, a até maxAngle dela. maxChecks limita os raios
function AimTargets.findNearest(aim: Aim, maxAngle: number, maxChecks: number): Target?
	local candidates: { Candidate } = {}
	for _, character in findEnemiesNearAim(aim, maxAngle) do
		addCandidates(candidates, aim, character, maxAngle)
	end
	table.sort(candidates, function(first: Candidate, second: Candidate)
		return first.angle < second.angle
	end)

	for index = 1, math.min(#candidates, maxChecks) do
		local candidate = candidates[index]
		-- O ponto fica dentro da peça, então o raio chega à superfície dela
		if castCharacter(aim, candidate.point - aim.origin) == candidate.character then
			return { character = candidate.character, point = candidate.point }
		end
	end

	return nil
end

return table.freeze(AimTargets)
