--!strict
-- Quem um bot poderia ver agora: inimigos vivos, no alcance e no campo de visão dele. Se algo os tampa,
-- é o BotSight que responde.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

local SIGHT = BotCombatConfig.Sight
local MIN_FACING = math.cos(math.rad(SIGHT.ConeAngle / 2))

-- isPriority vem antes de todos, e não muda a distância
export type Candidate = { character: Model, distance: number, isPriority: boolean }

export type Viewer = {
	position: Vector3, -- da cabeça
	direction: Vector3, -- para onde olha
	teamName: string,
	priority: Model?, -- quem carrega a bandeira do time dele
	attacker: Model?, -- quem o feriu há pouco, percebido de qualquer lado
	-- Recusa quem não pode ser alvo agora
	accepts: (candidate: Candidate) -> boolean,
}

type Entry = { character: Model, head: BasePart, teamName: string }

-- Compartilhada por todos os bots, que procuram várias vezes por segundo
local roster: { Entry } = {}
local rosterExpiresAt = 0

local BotEnemies = {}

local function refreshRoster()
	local now = os.clock()
	if now < rosterExpiresAt then
		return
	end

	rosterExpiresAt = now + SIGHT.RosterInterval
	table.clear(roster)
	for _, participant in ParticipantModule.findAll() do
		local character, head = CharacterModule.findAlive(participant)
		local team = ParticipantModule.getTeam(participant)
		if character and head and team then
			table.insert(roster, { character = character, head = head, teamName = team.Name })
		end
	end
end

-- Na horizontal, para a altura de um morro não tirar ninguém do campo de visão
local function isInCone(viewer: Viewer, offset: Vector3): boolean
	local flatOffset = Vector3.new(offset.X, 0, offset.Z)
	local flatDirection = Vector3.new(viewer.direction.X, 0, viewer.direction.Z)
	if flatOffset.Magnitude == 0 or flatDirection.Magnitude == 0 then
		return true
	end

	return flatOffset.Unit:Dot(flatDirection.Unit) >= MIN_FACING
end

-- Vivo, sem a proteção ao nascer e ainda no mundo
function BotEnemies.isTargetable(character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil
		and humanoid.Health > 0
		and character:IsDescendantOf(workspace)
		and character:FindFirstChildOfClass("ForceField") == nil
end

-- A distância até quem pode ser percebido, ou nil. Quem o feriu vem antes dos demais
local function measure(viewer: Viewer, entry: Entry): number?
	if entry.teamName == viewer.teamName then
		return nil
	end

	local offset = entry.head.Position - viewer.position
	local distance = offset.Magnitude
	if distance > SIGHT.Range or not BotEnemies.isTargetable(entry.character) then
		return nil
	end
	if entry.character == viewer.attacker then
		return 0
	end

	local isPerceived = distance <= SIGHT.AwareDistance or isInCone(viewer, offset)

	return if isPerceived then distance else nil
end

-- Se há um inimigo vivo até essa distância, mesmo sem o bot o ver
function BotEnemies.isAnyNear(position: Vector3, teamName: string, distance: number): boolean
	refreshRoster()
	for _, entry in roster do
		local isEnemy = entry.teamName ~= teamName
		if isEnemy and (entry.head.Position - position).Magnitude <= distance then
			return true
		end
	end

	return false
end

-- Na ordem em que devem ser conferidos
function BotEnemies.find(viewer: Viewer): { Model }
	refreshRoster()

	local candidates: { Candidate } = {}
	for _, entry in roster do
		local distance = measure(viewer, entry)
		if not distance then
			continue
		end

		local candidate = {
			character = entry.character,
			distance = distance,
			isPriority = entry.character == viewer.priority,
		}
		if viewer.accepts(candidate) then
			table.insert(candidates, candidate)
		end
	end
	table.sort(candidates, function(first, second)
		if first.isPriority ~= second.isPriority then
			return first.isPriority
		end

		return first.distance < second.distance
	end)

	local characters: { Model } = {}
	for index = 1, math.min(#candidates, SIGHT.MaxCandidates) do
		table.insert(characters, candidates[index].character)
	end

	return characters
end

return table.freeze(BotEnemies)
