--!strict
-- Os inimigos na mira do jogador: vivos, visíveis, no alcance e sem proteção ao nascer. Os filtros
-- baratos vêm antes, e só o que passa por eles gasta raio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

-- As peças do R6 que se veem. A raiz invisível não conta
local HEAD = "Head"
local BODY_PARTS = { HEAD, "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
-- Do centro do corpo até a ponta mais distante, para descartar cedo quem está longe da mira
local BODY_REACH = 6
-- Encolhe cada peça, para o ponto mirado não cair sobre o chão em que ela encosta
local SURFACE_INSET = Vector3.one * 0.05
-- Do ponto na superfície até o centro da peça, quanto a âncora entra nela
local ANCHOR_INSET = 0.6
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
	point: Vector3, -- do corpo, à vista e perto da mira
	anchor: Vector3, -- um pouco para dentro da mesma peça, para onde a mira é puxada
}

export type SearchLimits = {
	maxAngle: number, -- da mira, em radianos
	maxChecks: number, -- raios ao todo
	-- Raios de cada personagem na primeira passada. A partir de 2: a cabeça e o mais perto da mira
	firstChecksPerCharacter: number,
}

type Candidate = {
	character: Model,
	partName: string,
	point: Vector3,
	angle: number,
	isFirstPass: boolean,
}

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

local function isCloserToAim(first: Candidate, second: Candidate): boolean
	return first.angle < second.angle
end

local function isCheckedBefore(first: Candidate, second: Candidate): boolean
	if first.isFirstPass ~= second.isFirstPass then
		return first.isFirstPass
	end

	return isCloserToAim(first, second)
end

local function createCandidate(aim: Aim, character: Model, partName: string): Candidate?
	local part = character:FindFirstChild(partName)
	if not part or not part:IsA("BasePart") then
		return nil
	end

	local point = findAimedPoint(aim, part)
	local offset = point - aim.origin
	if offset.Magnitude < MIN_DISTANCE or offset.Magnitude > aim.maxDistance then
		return nil
	end

	return {
		character = character,
		partName = partName,
		point = point,
		angle = math.acos(math.clamp(offset.Unit:Dot(aim.direction), -1, 1)),
		isFirstPass = false,
	}
end

-- A última vaga é da cabeça, se ela não entrou entre os mais próximos: acima de uma cobertura baixa
-- só ela aparece, e ficaria atrás do tronco e dos braços escondidos
local function markFirstPass(candidates: { Candidate }, count: number)
	table.sort(candidates, isCloserToAim)
	for index = count + 1, #candidates do
		if candidates[index].partName == HEAD then
			table.insert(candidates, count, table.remove(candidates, index) :: Candidate)
			break
		end
	end

	for index = 1, math.min(#candidates, count) do
		candidates[index].isFirstPass = true
	end
end

local function findCandidates(aim: Aim, character: Model, limits: SearchLimits): { Candidate }
	local candidates: { Candidate } = {}
	for _, partName in BODY_PARTS do
		local candidate = createCandidate(aim, character, partName)
		if candidate and candidate.angle <= limits.maxAngle then
			table.insert(candidates, candidate)
		end
	end
	markFirstPass(candidates, limits.firstChecksPerCharacter)

	return candidates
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

-- O inimigo visível mais perto da mira. A primeira passada testa poucos pontos de cada um, para um
-- escondido não tirar a vez de um visível ao lado; os raios que sobram vão para os outros pontos,
-- para achar quem tem só parte do corpo à mostra
function AimTargets.findNearest(aim: Aim, limits: SearchLimits): Target?
	local candidates: { Candidate } = {}
	for _, character in findEnemiesNearAim(aim, limits.maxAngle) do
		local own = findCandidates(aim, character, limits)
		table.move(own, 1, #own, #candidates + 1, candidates)
	end
	table.sort(candidates, isCheckedBefore)

	for index = 1, math.min(#candidates, limits.maxChecks) do
		local candidate = candidates[index]
		-- O ponto fica dentro da peça, então o raio chega à superfície dela
		if castCharacter(aim, candidate.point - aim.origin) == candidate.character then
			local part = candidate.character:FindFirstChild(candidate.partName) :: BasePart
			-- Na cabeça a mira não é puxada para o centro, para o tiro não ir sozinho nela
			local inset = if candidate.partName == HEAD then 0 else ANCHOR_INSET

			return {
				character = candidate.character,
				point = candidate.point,
				anchor = candidate.point:Lerp(part.Position, inset),
			}
		end
	end

	return nil
end

return table.freeze(AimTargets)
