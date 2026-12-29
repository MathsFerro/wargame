--!strict
-- Os toques nos prompts das bandeiras. O server mede o tempo: o client só diz quando começou e
-- quando soltou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagService = require(script.Parent.FlagService)

type Hold = {
	teamName: string, -- o da bandeira
	revision: number,
	startedAt: number,
}

local MIN_RELEASE_DURATION = FlagConfig.HoldDuration - FlagConfig.Server.ReleaseTolerance

local holds: { [Player]: Hold } = {}

local FlagHolds = {}

-- A bandeira não mudou desde o começo e o jogador continua podendo agir
local function isStillValid(player: Player, hold: Hold): boolean
	return FlagService.findRevision(player, hold.teamName, false) == hold.revision
end

local function complete(player: Player, hold: Hold)
	holds[player] = nil
	if isStillValid(player, hold) then
		FlagService.interact(player, hold.teamName)
	end
end

function FlagHolds.start(player: Player, teamName: string)
	local revision = FlagService.findRevision(player, teamName, true)
	holds[player] = if revision
		then { teamName = teamName, revision = revision, startedAt = os.clock() }
		else nil
end

function FlagHolds.release(player: Player, teamName: string)
	local hold = holds[player]
	if not hold or hold.teamName ~= teamName then
		return
	end

	if os.clock() - hold.startedAt >= MIN_RELEASE_DURATION then
		complete(player, hold)
	else
		holds[player] = nil
	end
end

function FlagHolds.forget(player: Player)
	holds[player] = nil
end

-- Morrer, sair do alcance ou a bandeira mudar cancela o toque
function FlagHolds.step()
	local now = os.clock()
	for player, hold in holds do
		if not isStillValid(player, hold) then
			holds[player] = nil
		elseif now - hold.startedAt >= FlagConfig.HoldDuration then
			complete(player, hold)
		end
	end
end

return table.freeze(FlagHolds)
