--!strict
-- Quais inimigos estão na mira do Binóculo: vivos, à vista, no alcance e dentro da folga.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

-- As peças do R6 que se veem. A raiz invisível não conta
local BODY_PARTS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
-- Do centro do corpo até a ponta mais distante, para descartar cedo quem está longe da mira
local BODY_REACH = 6
-- Encolhe cada peça, para o ponto mirado não cair sobre o chão em que ela encosta
local SURFACE_INSET = Vector3.one * 0.05

export type Aim = {
	origin: Vector3, -- a cabeça de quem olha
	direction: Vector3, -- unitária
	teamName: string, -- de quem olha
	isMarked: (character: Model) -> boolean,
}

type Candidate = { character: Model, angle: number, isMarked: boolean }

local BinocularsTargets = {}

local function getAngle(aim: Aim, point: Vector3): number
	local offset = point - aim.origin

	return math.acos(math.clamp(offset.Unit:Dot(aim.direction), -1, 1))
end

-- O ponto da peça mais perto da linha da mira
local function findAimedPoint(aim: Aim, part: BasePart): Vector3
	local along = math.max((part.Position - aim.origin):Dot(aim.direction), 0)
	local onRay = part.CFrame:PointToObjectSpace(aim.origin + aim.direction * along)
	local half = (part.Size / 2 - SURFACE_INSET):Max(Vector3.zero)

	return part.CFrame:PointToWorldSpace(onRay:Max(-half):Min(half))
end

local function isVisible(from: Vector3, to: Vector3): boolean
	return SceneryModule.isVisible(from, to) and not SmokeVolumeModule.isSegmentBlocked(from, to)
end

local function isNearAim(aim: Aim, character: Model): boolean
	local offset = character:GetPivot().Position - aim.origin
	local along = offset:Dot(aim.direction)
	if along <= 0 or offset.Magnitude > BinocularsConfig.Range + BODY_REACH then
		return false
	end

	local reach = BODY_REACH + along * math.tan(BinocularsConfig.TargetAngle)

	return (offset - aim.direction * along).Magnitude <= reach
end

-- O menor ângulo entre a mira e uma parte à vista do corpo, ou nil se nenhuma está na mira
local function findVisibleAngle(aim: Aim, character: Model): number?
	local best: number? = nil
	for _, name in BODY_PARTS do
		local part = character:FindFirstChild(name)
		if not part or not part:IsA("BasePart") then
			continue
		end

		local point = findAimedPoint(aim, part)
		local angle = getAngle(aim, point)
		local isBetter = angle <= BinocularsConfig.TargetAngle and (not best or angle < best)
		local isInRange = (point - aim.origin).Magnitude <= BinocularsConfig.Range
		if isBetter and isInRange and isVisible(aim.origin, point) then
			best = angle
		end
	end

	return best
end

local function isLivingEnemy(aim: Aim, character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil
		and humanoid.Health > 0
		and character:IsDescendantOf(workspace)
		and CharacterLookupModule.getTeamName(character) ~= aim.teamName
end

local function findCandidates(aim: Aim): { Candidate }
	local candidates: { Candidate } = {}
	for _, character in CharacterLookupModule.findAll() do
		if not isLivingEnemy(aim, character) or not isNearAim(aim, character) then
			continue
		end

		local angle = findVisibleAngle(aim, character)
		if angle then
			local isMarked = aim.isMarked(character)
			table.insert(candidates, { character = character, angle = angle, isMarked = isMarked })
		end
	end

	return candidates
end

-- Os mais perto do centro da mira, até o máximo por marcação. Os ainda não marcados vêm antes
function BinocularsTargets.find(aim: Aim): { Model }
	local candidates = findCandidates(aim)
	table.sort(candidates, function(first, second)
		if first.isMarked ~= second.isMarked then
			return second.isMarked
		end

		return first.angle < second.angle
	end)

	local targets: { Model } = {}
	for index = 1, math.min(#candidates, BinocularsConfig.MaxTargets) do
		table.insert(targets, candidates[index].character)
	end

	return targets
end

return table.freeze(BinocularsTargets)
