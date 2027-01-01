--!strict
-- Os toques nas bandeiras, pelo prompt de um jogador ou por um bot. O server mede o tempo: o client só
-- diz quando começou e quando soltou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagService = require(script.Parent.FlagService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

type Participant = ParticipantModule.Participant

type Hold = {
	teamName: string, -- o da bandeira
	revision: number,
	startedAt: number,
	-- Uma regra a mais de quem toca, conferida ao completar
	canComplete: (() -> boolean)?,
}

local MIN_RELEASE_DURATION = FlagConfig.HoldDuration - FlagConfig.Server.ReleaseTolerance

local holds: { [Participant]: Hold } = {}

local FlagHolds = {}

-- A bandeira não mudou desde o começo e o participante continua podendo agir
local function isStillValid(participant: Participant, hold: Hold): boolean
	return FlagService.findRevision(participant, hold.teamName, false) == hold.revision
end

local function complete(participant: Participant, hold: Hold)
	holds[participant] = nil
	local canComplete = not hold.canComplete or hold.canComplete()
	if canComplete and isStillValid(participant, hold) then
		FlagService.interact(participant, hold.teamName)
	end
end

-- Retorna se o toque começou
function FlagHolds.start(
	participant: Participant,
	teamName: string,
	canComplete: (() -> boolean)?
): boolean
	local revision = FlagService.findRevision(participant, teamName, true)
	holds[participant] = if revision
		then {
			teamName = teamName,
			revision = revision,
			startedAt = os.clock(),
			canComplete = canComplete,
		}
		else nil

	return revision ~= nil
end

function FlagHolds.isHolding(participant: Participant): boolean
	return holds[participant] ~= nil
end

function FlagHolds.release(participant: Participant, teamName: string)
	local hold = holds[participant]
	if not hold or hold.teamName ~= teamName then
		return
	end

	if os.clock() - hold.startedAt >= MIN_RELEASE_DURATION then
		complete(participant, hold)
	else
		holds[participant] = nil
	end
end

function FlagHolds.forget(participant: Participant)
	holds[participant] = nil
end

-- Morrer, sair do alcance ou a bandeira mudar cancela o toque
function FlagHolds.step()
	local now = os.clock()
	for participant, hold in holds do
		if not isStillValid(participant, hold) then
			holds[participant] = nil
		elseif now - hold.startedAt >= FlagConfig.HoldDuration then
			complete(participant, hold)
		end
	end
end

return table.freeze(FlagHolds)
