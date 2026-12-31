--!strict
-- Regra de quem sobe em uma escada: reconhece pela posição, guarda o item da mão e o devolve ao sair.
-- Nada vem do client: o estado do Humanoid, que ele controla, só apressa o reconhecimento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LeanService = require(script.Parent.Parent.Lean.LeanService)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)

export type EnterObserver = (player: Player) -> ()

-- Quem está subindo agora
type Climber = {
	character: Model,
	humanoid: Humanoid,
	storedTool: Tool?, -- o que tinha na mão ao entrar; nil de mãos vazias
}

-- Busca ampla em volta da raiz. Precisa alcançar o último degrau com os pés no topo da escada
local SEARCH_SIZE = Vector3.new(4, 8, 4)

local REACH = LadderConfig.Reach

local climbers: { [Player]: Climber } = {}
-- Desde quando cada um está junto a uma escada e sem apoio, em os.clock()
local hangingSince: { [Player]: number } = {}
local enterObservers: { EnterObserver } = {}

local LadderService = {}

local function isBeside(ladder: BasePart, character: Model, root: BasePart): boolean
	local construction = ConstructionModule.find(ladder)
	local volume = ConstructionModule.findVolume(ladder)
	if not construction or not construction.NeedsFace or not volume then
		return false
	end

	local offset = volume.cframe:PointToObjectSpace(root.Position)
	local halfSize = volume.size / 2
	local feet = BlockSpaceModule.getFeetHeight(character, root) - volume.cframe.Y

	return math.abs(offset.X) <= halfSize.X + REACH.Side
		and math.abs(offset.Z) <= halfSize.Z + REACH.Depth
		and offset.Y >= -halfSize.Y
		and feet <= halfSize.Y + REACH.Top
end

local function isBesideLadder(character: Model, root: BasePart): boolean
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(root.Position), SEARCH_SIZE) do
		if isBeside(ConstructionModule.findRoot(part), character, root) then
			return true
		end
	end

	return false
end

-- Junto a uma escada e sem apoio nos pés. Para começar, também o estado de subida ou tempo demais assim:
-- pular ou cair ao lado dela não guarda o item
local function isClimbing(player: Player, character: Model, humanoid: Humanoid): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	local isHanging = root ~= nil
		and root:IsA("BasePart")
		and isBesideLadder(character, root)
		and not BlockSpaceModule.isStanding(character, root)
	if not isHanging then
		hangingSince[player] = nil
		return false
	end

	local now = os.clock()
	local since = hangingSince[player] or now
	hangingSince[player] = since

	return climbers[player] ~= nil
		or humanoid:GetState() == Enum.HumanoidStateType.Climbing
		or now - since > LadderConfig.UnseenDelay
end

local function canHold(player: Player, tool: Tool): boolean
	local isEmpty = ThrowableConfig.Throwables[tool.Name] ~= nil
		and ThrowableService.getCount(player) <= 0

	return not isEmpty and not GadgetService.isRecharging(player, tool.Name)
end

-- O item de antes ou, se ele não puder ser sacado, a primária
local function returnTool(player: Player, climber: Climber)
	local stored = climber.storedTool
	local isInGame = player.Character == climber.character and climber.humanoid.Health > 0
	if not stored or not isInGame then
		return
	end

	local tool: Tool? = stored
	if stored.Parent ~= player:FindFirstChildOfClass("Backpack") or not canHold(player, stored) then
		local _, primary = StarterToolService.findPrimary(player)
		tool = primary
	end
	if tool then
		climber.humanoid:EquipTool(tool)
	end
end

local function leave(player: Player)
	local climber = climbers[player]
	if not climber then
		return
	end

	climbers[player] = nil
	climber.character:SetAttribute(LadderConfig.CharacterAttribute, false)
	WalkSpeedService.release(climber.humanoid, "Ladder")
	returnTool(player, climber)
end

local function enter(player: Player, character: Model, humanoid: Humanoid)
	climbers[player] = {
		character = character,
		humanoid = humanoid,
		storedTool = character:FindFirstChildWhichIsA("Tool"),
	}
	character:SetAttribute(LadderConfig.CharacterAttribute, true)
	WalkSpeedService.request(humanoid, "Ladder", LadderConfig.WalkSpeed)
	LeanService.stop(player)
	for _, observer in enterObservers do
		observer(player)
	end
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
		hangingSince[player] = nil
		leave(player)
		return
	end

	if not isClimbing(player, character, humanoid) then
		leave(player)
		return
	end

	if not climbers[player] then
		enter(player, character, humanoid)
	end
	-- Ao entrar e também depois: um client modificado pode sacar de novo
	if character:FindFirstChildWhichIsA("Tool") then
		humanoid:UnequipTools()
	end
end

-- Avisa cada jogador que começa a subir
function LadderService.observeEnter(observer: EnterObserver)
	table.insert(enterObservers, observer)
end

function LadderService.init()
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		hangingSince[player] = nil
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
