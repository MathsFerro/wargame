--!strict
-- Regra de quem sobe em uma escada: reconhece pela posição e mantém na mão o item com que ele
-- chegou, sem deixar trocar. As ações com item são recusadas por quem lê o atributo publicado aqui.
-- Nada vem do client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LadderReachModule = require(ReplicatedStorage.Shared.Modules.LadderReachModule)
local LeanService = require(script.Parent.Parent.Lean.LeanService)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)

export type Observer = (player: Player) -> ()

-- Quem está subindo agora
type Climber = {
	character: Model,
	humanoid: Humanoid,
	heldTool: Tool?, -- o que tinha na mão ao entrar; nil de mãos vazias
}

-- A última conferência de quem está junto a uma escada
type Sample = {
	height: number,
	time: number, -- em os.clock()
	hangingSince: number?, -- desde quando está sem apoio e quase sem subir nem cair
}

local climbers: { [Player]: Climber } = {}
local samples: { [Player]: Sample } = {}
local enterObservers: { Observer } = {}
local exitObservers: { Observer } = {}

local LadderService = {}

-- Subindo ou parado na escada, a altura muda devagar; em um pulo ou queda ao lado dela, só por um
-- instante. Medido pela posição, e não pela velocidade que o client informa
local function hasHungLongEnough(player: Player, root: BasePart, isStanding: boolean): boolean
	local now = os.clock()
	local last = samples[player]
	local sample: Sample = { height = root.Position.Y, time = now }
	samples[player] = sample
	if not last or isStanding then
		return false
	end

	local speed = math.abs(sample.height - last.height) / (now - last.time)
	if speed > LadderConfig.SlowSpeed then
		return false
	end

	local hangingSince = last.hangingSince or now
	sample.hangingSince = hangingSince

	return now - hangingSince > LadderConfig.HangingDelay
end

-- Junto a uma escada e sem apoio nos pés
local function isClimbing(player: Player, character: Model): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	local contact = if root and root:IsA("BasePart")
		then LadderReachModule.find(character, root)
		else nil
	if not root or not contact then
		samples[player] = nil
		return false
	end

	-- De frente para a escada: virado de lado, a sonda alcançaria os degraus
	local isStanding =
		BlockSpaceModule.isStanding(character, root :: BasePart, contact.frame.LookVector)
	local isHanging = hasHungLongEnough(player, root :: BasePart, isStanding)

	return isHanging or (climbers[player] ~= nil and not isStanding)
end

local function notify(observers: { Observer }, player: Player)
	for _, observer in observers do
		observer(player)
	end
end

-- O item fica na mão. A troca só vem de um client modificado ou de um equipar que cruzou com a
-- entrada na escada, e é desfeita
local function holdTool(player: Player, climber: Climber)
	local character = climber.character
	local isSameTool = character:FindFirstChildWhichIsA("Tool") == climber.heldTool
	if isSameTool and not CharacterModule.hasSeveralTools(character) then
		return
	end

	climber.humanoid:UnequipTools()
	local held = climber.heldTool
	if held and held.Parent == player:FindFirstChildOfClass("Backpack") then
		climber.humanoid:EquipTool(held)
	end
end

-- Quem arremessou a última unidade já na escada não pôde voltar ao item anterior
local function replaceEmptyThrowable(player: Player, climber: Climber)
	local tool = climber.character:FindFirstChildWhichIsA("Tool")
	local isEmpty = tool ~= nil
		and ThrowableConfig.Throwables[tool.Name] ~= nil
		and ThrowableService.getCount(player) <= 0
	local isInGame = player.Character == climber.character and climber.humanoid.Health > 0
	if not isEmpty or not isInGame then
		return
	end

	local _, primary = StarterToolService.findPrimary(player)
	if primary then
		climber.humanoid:EquipTool(primary)
	end
end

local function leave(player: Player)
	local climber = climbers[player]
	if not climber then
		return
	end

	climbers[player] = nil
	climber.character:SetAttribute(LadderConfig.CharacterAttribute, false)
	replaceEmptyThrowable(player, climber)
	notify(exitObservers, player)
end

local function enter(player: Player, character: Model, humanoid: Humanoid)
	climbers[player] = {
		character = character,
		humanoid = humanoid,
		heldTool = character:FindFirstChildWhichIsA("Tool"),
	}
	character:SetAttribute(LadderConfig.CharacterAttribute, true)
	LeanService.stop(player)
	notify(enterObservers, player)
end

local function update(player: Player)
	local character = CharacterModule.findAlive(player)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local climber = climbers[player]
	-- Renasceu entre duas conferências
	if climber and climber.character ~= character then
		leave(player)
	end
	if not character or not humanoid then
		samples[player] = nil
		leave(player)
		return
	end

	if not isClimbing(player, character) then
		leave(player)
		return
	end

	local current = climbers[player]
	if current then
		holdTool(player, current)
	else
		enter(player, character, humanoid)
	end
end

-- Avisa cada jogador que começa a subir
function LadderService.observeEnter(observer: Observer)
	table.insert(enterObservers, observer)
end

-- Avisa cada jogador que deixa a escada, inclusive por morte ou saída do servidor
function LadderService.observeExit(observer: Observer)
	table.insert(exitObservers, observer)
end

function LadderService.init()
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		samples[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(LadderConfig.CheckInterval)
			for _, player in Players:GetPlayers() do
				update(player)
			end
		end
	end)
end

return table.freeze(LadderService)
