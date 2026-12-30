--!strict
-- Regra da Captura a Bandeira: cada bandeira na base, carregada ou caída, e o placar de
-- capturas. O client só lê os atributos dos modelos e dos times.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local FlagCarrier = require(script.Parent.FlagCarrier)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagFactory = require(script.Parent.FlagFactory)
local FlagRulesModule = require(ReplicatedStorage.Shared.Modules.FlagRulesModule)
local ReachModule = require(script.Parent.Parent.Modules.ReachModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local STATES = FlagConfig.States
local SERVER = FlagConfig.Server
local MAX_DISTANCE = FlagConfig.Prompt.MaxDistance + SERVER.DistanceTolerance

type Flag = {
	read teamName: string,
	read model: Model,
	read home: Vector3, -- no chão da base
	state: string,
	position: Vector3, -- na base ou onde caiu
	revision: number, -- muda a cada transição, para cancelar toques em andamento
	returnsAt: number,
	carrier: FlagCarrier.FlagCarrier?,
	supportConnections: { RBXScriptConnection },
}

type CaptureObserver = (player: Player, captures: number) -> ()
type ReturnObserver = (player: Player) -> ()

local flags: { [string]: Flag } = {}
local captureObservers: { CaptureObserver } = {}
local returnObservers: { ReturnObserver } = {}
-- Entre uma partida e outra ninguém pega, devolve nem captura
local isLocked = false

local FlagService = {}

-- Carregada, a bandeira some do mapa: quem a mostra é o marcador sobre o portador
local function setModelVisible(model: Model, isVisible: boolean)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part ~= model.PrimaryPart then
			part.Transparency = if isVisible then 0 else 1
		end
	end
end

local function disconnectSupport(flag: Flag)
	for _, connection in flag.supportConnections do
		connection:Disconnect()
	end
	table.clear(flag.supportConnections)
end

local function releaseCarrier(flag: Flag)
	if flag.carrier then
		flag.carrier:Destroy()
		flag.carrier = nil
	end
	flag.model:SetAttribute(FlagConfig.CarrierAttribute, nil)
end

local function publish(flag: Flag, state: string)
	flag.state = state
	flag.revision += 1
	setModelVisible(flag.model, state ~= STATES.Carried)
	flag.model:SetAttribute(FlagConfig.StateAttribute, state)
end

local function returnHome(flag: Flag)
	releaseCarrier(flag)
	disconnectSupport(flag)
	flag.position = flag.home
	flag.model:PivotTo(CFrame.new(flag.home))
	flag.model:SetAttribute(FlagConfig.ReturnsAtAttribute, nil)
	publish(flag, STATES.Base)
end

local fall: (flag: Flag) -> ()

-- O apoio pode ser destruído ou só retirado do mapa, como o que volta a um pool
local function watchSupport(flag: Flag, support: BasePart)
	local function onLost()
		-- Os dois sinais avisam a mesma perda
		disconnectSupport(flag)
		-- Adiado, para o apoio já ter saído do mundo
		task.defer(fall, flag)
	end

	table.insert(flag.supportConnections, support.Destroying:Connect(onLost))
	table.insert(
		flag.supportConnections,
		support.AncestryChanged:Connect(function(_, parent: Instance?)
			if parent ~= workspace and not (parent and parent:IsDescendantOf(workspace)) then
				onLost()
			end
		end)
	)
end

-- Assenta no apoio abaixo de point. Sem apoio (queda do mapa), volta à base
local function settle(flag: Flag, point: Vector3): boolean
	local position, support =
		SceneryModule.findSupport(point, Vector3.zAxis, SERVER.Footprint, SERVER.MaxFallDistance)
	if not position or not support then
		returnHome(flag)
		return false
	end

	disconnectSupport(flag)
	flag.position = position
	flag.model:PivotTo(CFrame.new(position))
	watchSupport(flag, support)

	return true
end

-- O apoio sumiu: cai até o próximo, sem reiniciar o tempo
function fall(flag: Flag)
	if flag.state ~= STATES.Dropped then
		return
	end

	if settle(flag, flag.position + Vector3.yAxis * SERVER.ResettleLift) then
		flag.revision += 1
	end
end

local function drop(flag: Flag)
	local carrier = flag.carrier
	if not carrier then
		return
	end

	local point = carrier:getPosition()
	releaseCarrier(flag)
	if not settle(flag, point) then
		return
	end

	flag.returnsAt = workspace:GetServerTimeNow() + FlagConfig.ReturnDelay
	flag.model:SetAttribute(FlagConfig.ReturnsAtAttribute, flag.returnsAt)
	publish(flag, STATES.Dropped)
end

local function take(flag: Flag, player: Player, character: Model)
	disconnectSupport(flag)
	CharacterDamageModule.endSpawnProtection(character)
	flag.model:SetAttribute(FlagConfig.ReturnsAtAttribute, nil)
	flag.model:SetAttribute(FlagConfig.CarrierAttribute, player.UserId)
	publish(flag, STATES.Carried)
	-- Por último: quem já não pode carregar a derruba na hora
	local carrier = FlagCarrier.new(player, character, function()
		drop(flag)
	end)
	flag.carrier = carrier
	carrier:check()
end

local function capture(flag: Flag, player: Player, team: Team)
	local captures = team:GetAttribute(FlagConfig.ScoreAttribute) :: number + 1
	team:SetAttribute(FlagConfig.ScoreAttribute, captures)
	returnHome(flag)
	for _, observer in captureObservers do
		observer(player, captures)
	end
end

local function isInCaptureZone(character: Model, home: Vector3): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local offset = root.Position - home
	local height = BlockSpaceModule.getFeetHeight(character, root) - home.Y

	return math.abs(offset.X) <= FlagConfig.Capture.HalfSize
		and math.abs(offset.Z) <= FlagConfig.Capture.HalfSize
		and height <= FlagConfig.Capture.MaxHeight
		-- Embaixo do chão da base também não vale
		and height >= -FlagConfig.Capture.MaxHeight
end

local function updateCarried(flag: Flag, carrier: FlagCarrier.FlagCarrier)
	carrier:track()

	local team = carrier.player.Team
	local ownFlag = if team then flags[team.Name] else nil
	local character = CharacterModule.findAlive(carrier.player)
	if
		team
		and ownFlag
		and ownFlag.state == STATES.Base
		and character
		and isInCaptureZone(character, ownFlag.home)
	then
		capture(flag, carrier.player, team)
	end
end

local function update()
	local now = workspace:GetServerTimeNow()
	for _, flag in flags do
		if flag.carrier then
			updateCarried(flag, flag.carrier)
		elseif flag.state == STATES.Dropped and now >= flag.returnsAt then
			returnHome(flag)
		end
	end
end

-- nil se o jogador não pode agir sobre a bandeira agora. checksSight custa um raio, e por isso
-- quem consulta a cada frame o dispensa
local function findAction(
	player: Player,
	flag: Flag,
	checksSight: boolean
): (FlagRulesModule.Action?, Model?)
	local character, head = CharacterModule.findAlive(player)
	local team = player.Team
	if isLocked or not character or not head or not team then
		return nil, nil
	end

	local point = flag.position + Vector3.yAxis * FlagConfig.Prompt.Height
	local isReachable = if checksSight
		then ReachModule.canReach(character, head, point, MAX_DISTANCE)
		else ReachModule.isNear(character, point, MAX_DISTANCE)
	if not isReachable then
		return nil, nil
	end

	return FlagRulesModule.findAction(flag.teamName, flag.state, team.Name), character
end

-- A revisão da bandeira que o jogador pode pegar ou devolver agora, ou nil se não pode
function FlagService.findRevision(player: Player, teamName: string, checksSight: boolean): number?
	local flag = flags[teamName]
	if not flag or not findAction(player, flag, checksSight) then
		return nil
	end

	return flag.revision
end

-- Pega ou devolve. Nada aqui pode pausar a thread: só o primeiro toque completo vale
function FlagService.interact(player: Player, teamName: string)
	local flag = flags[teamName]
	if not flag then
		return
	end

	local action, character = findAction(player, flag, true)
	if action == "Return" then
		returnHome(flag)
		for _, observer in returnObservers do
			observer(player)
		end
	elseif action == "Take" and character then
		take(flag, player, character)
	end
end

-- captures é o total do time depois desta captura
function FlagService.observeCaptures(observer: CaptureObserver)
	table.insert(captureObservers, observer)
end

-- Só a devolução feita por um jogador, e não o retorno automático
function FlagService.observeReturns(observer: ReturnObserver)
	table.insert(returnObservers, observer)
end

-- Fim da partida: as bandeiras voltam à base e o placar fica como está
function FlagService.lock()
	isLocked = true
	for _, flag in flags do
		returnHome(flag)
	end
end

local function clearCaptures()
	for _, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name)
		team:SetAttribute(FlagConfig.ScoreAttribute, 0)
	end
end

-- Começo de uma partida
function FlagService.reset()
	clearCaptures()
	isLocked = false
end

local function createFlags()
	for teamName, model in FlagFactory.create() do
		local home = model:GetAttribute(FlagConfig.HomeAttribute) :: Vector3
		flags[teamName] = {
			teamName = teamName,
			model = model,
			home = home,
			state = STATES.Base,
			position = home,
			revision = 0,
			returnsAt = 0,
			supportConnections = {},
		}
	end
end

-- Outro mapa carregado: as bandeiras passam para os marcadores dele
function FlagService.rebuild()
	for _, flag in flags do
		releaseCarrier(flag)
		disconnectSupport(flag)
		flag.model:Destroy()
	end
	table.clear(flags)
	createFlags()
end

function FlagService.init()
	clearCaptures()
	createFlags()

	Players.PlayerRemoving:Connect(function(player)
		for _, flag in flags do
			if flag.carrier and flag.carrier.player == player then
				drop(flag)
			end
		end
	end)
	RunService.Heartbeat:Connect(update)
end

return table.freeze(FlagService)
