--!strict
-- Regra do Binóculo no server: enche o próprio progresso de quem segura o botão, pelo próprio
-- relógio, marca para o time quem estiver na mira ao encher e premia quem marcou. O client só diz para onde olha.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local BinocularsTargets = require(script.Parent.BinocularsTargets)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionService = require(script.Parent.Parent.Progression.ProgressionService)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)

local TOOL_NAME = GadgetConfig.Gadgets.Binoculars.Id
local MINIMUM_DRAW_AGE = GadgetConfig.DrawDuration - GadgetConfig.Server.DrawTolerance
-- O progresso com que soltar o botão ainda vale
local RELEASE_PROGRESS = 1
	- BinocularsConfig.Server.ReleaseTolerance / BinocularsConfig.FillDuration

-- Enquanto o botão está pressionado
type Session = {
	character: Model,
	progress: number, -- de 0 a 1
	updatedAt: number,
}
type Aim = { direction: Vector3, receivedAt: number }

-- targets vem vazio quando a barra enche sem ninguém na mira
export type CompletionObserver = (marker: Player, team: Team, targets: { Model }) -> ()
export type HoldObserver = (player: Player) -> ()

local sessions: { [Player]: Session } = {}
local aims: { [Player]: Aim } = {}
-- Fim de cada marca, em os.clock(), por time de quem marcou
local marks: { [string]: { [Model]: number } } = {}
-- Última vez que cada jogador pontuou com cada alvo. Por UserId, para sobreviver à reconexão
local rewardTimes: { [number]: { [string]: number } } = {}
local holdObservers: { HoldObserver } = {}
local completionObserver: CompletionObserver? = nil

local BinocularsService = {}

-- O personagem e a cabeça de quem está vivo com o Binóculo na mão, ou nil
local function findHolder(player: Player): (Model?, BasePart?)
	local character, head = CharacterModule.findAlive(player)
	if not character or not character:FindFirstChild(TOOL_NAME) then
		return nil, nil
	end

	if CharacterModule.hasSeveralTools(character) then
		return nil, nil
	end

	return character, head
end

local function isMarked(teamName: string, character: Model): boolean
	local teamMarks = marks[teamName]
	local endsAt = if teamMarks then teamMarks[character] else nil

	return endsAt ~= nil and endsAt > os.clock()
end

local function saveMark(teamName: string, target: Model)
	local teamMarks = marks[teamName] or {}
	marks[teamName] = teamMarks
	local now = os.clock()
	for character, endsAt in teamMarks do
		if endsAt <= now then
			teamMarks[character] = nil
		end
	end
	teamMarks[target] = now + BinocularsConfig.MarkDuration
end

-- O mesmo alvo mesmo depois de morrer: o jogador pela conta, o bot pelo id da vaga e o boneco pelo lugar onde fica
local function getTargetKey(target: Model): string
	local participant = ParticipantModule.fromCharacter(target)
	if participant then
		return tostring(ParticipantModule.getId(participant))
	end

	local position = target:GetPivot().Position

	return `{target.Name}:{math.round(position.X)}:{math.round(position.Z)}`
end

local function reward(marker: Player, target: Model)
	local times = rewardTimes[marker.UserId] or {}
	rewardTimes[marker.UserId] = times
	local key = getTargetKey(target)
	local now = os.clock()
	local lastTime = times[key]
	if lastTime and now - lastTime < BinocularsConfig.RewardCooldown then
		return
	end

	times[key] = now
	local participant = ParticipantModule.fromCharacter(target)
	if participant then
		ScoreService.reward(marker, BinocularsConfig.Points, participant)
	else
		ProgressionService.rewardDummy(marker, BinocularsConfig.Points)
	end
end

local function findTargets(player: Player, head: BasePart, team: Team): { Model }
	local aim = aims[player]
	if not aim or os.clock() - aim.receivedAt > BinocularsConfig.Server.AimTimeout then
		return {}
	end

	local viewer = player.Character
	if not viewer or not LeanSpaceModule.isHeadClear(viewer, head) then
		return {}
	end

	return BinocularsTargets.find({
		origin = head.Position,
		direction = aim.direction,
		teamName = team.Name,
		isMarked = function(character)
			return isMarked(team.Name, character)
		end,
	})
end

-- A barra cheia: marca quem estiver na mira agora e recomeça
local function complete(player: Player, session: Session, head: BasePart)
	session.progress = 0
	local team = player.Team
	if not team then
		return
	end

	local targets = findTargets(player, head, team)
	for _, target in targets do
		saveMark(team.Name, target)
		reward(player, target)
	end
	if completionObserver then
		completionObserver(player, team, targets)
	end
end

-- Avança o progresso até agora. Retorna a cabeça de quem ainda pode marcar
local function step(player: Player, session: Session): BasePart?
	local now = os.clock()
	local deltaTime = now - session.updatedAt
	session.updatedAt = now

	local character, head = findHolder(player)
	-- Guardado, morto ou durante o saque, o progresso zera
	if
		not character
		or not head
		or not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE)
	then
		session.progress = 0
		return nil
	end

	session.progress += deltaTime / BinocularsConfig.FillDuration
	if session.progress >= 1 then
		complete(player, session, head)
	end

	return head
end

local function updateSessions()
	for player, session in sessions do
		-- O aperto não passa de um nascimento para o outro
		if player.Character ~= session.character then
			sessions[player] = nil
		else
			step(player, session)
		end
	end
end

local function release(player: Player)
	local session = sessions[player]
	if not session then
		return
	end

	sessions[player] = nil
	if player.Character ~= session.character then
		return
	end

	local head = step(player, session)
	if head and session.progress >= RELEASE_PROGRESS then
		complete(player, session, head)
	end
end

local function hold(player: Player)
	local character = findHolder(player)
	if not character or sessions[player] then
		return
	end

	sessions[player] = {
		character = character,
		progress = 0,
		updatedAt = os.clock(),
	}
	for _, observer in holdObservers do
		observer(player)
	end
end

-- isHeld já chega como booleano, validado pelo controller
function BinocularsService.setHeld(player: Player, isHeld: boolean)
	if isHeld then
		hold(player)
	else
		release(player)
	end
end

-- direction já chega como vetor unitário, validado pelo controller
function BinocularsService.setAim(player: Player, direction: Vector3)
	aims[player] = { direction = direction, receivedAt = os.clock() }
end

-- Os losangos quem tira é cada client, ao ver a partida acabar
function BinocularsService.clearMarks()
	table.clear(marks)
end

function BinocularsService.observeHoldStart(observer: HoldObserver)
	table.insert(holdObservers, observer)
end

function BinocularsService.observeCompletion(observer: CompletionObserver)
	completionObserver = observer
end

function BinocularsService.init()
	RunService.Heartbeat:Connect(updateSessions)
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
		aims[player] = nil
	end)
end

return table.freeze(BinocularsService)
