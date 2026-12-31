--!strict
-- Regra da água rasa: quem está dentro dela, ou no ar sobre ela, anda mais devagar e não corre. Tudo é
-- conferido aqui, sem nada vindo do client.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)
local WaterConfig = require(ReplicatedStorage.Shared.WaterConfig)

type Participant = ParticipantModule.Participant

export type EnterObserver = (player: Player) -> ()

type Wader = { character: Model, humanoid: Humanoid }

local waters: { [BasePart]: true } = {}
-- Quem está na água agora
local waders: { [Participant]: Wader } = {}
local enterObservers: { EnterObserver } = {}

local WaterService = {}

-- As cópias guardadas dos mapas também têm a tag: só vale a água que está no mundo
local function addWater(water: Instance)
	if water:IsA("BasePart") and water:IsDescendantOf(workspace) then
		waters[water] = true
	end
end

local function removeWater(water: Instance)
	waters[water :: BasePart] = nil
end

-- Pela conta, e não por uma consulta física: a água não colide nem aparece nas consultas. Quem
-- está na margem ou em cima de uma construção tem um apoio acima da superfície. No ar sobre a água
-- também conta: o contato de quem pula sem parar é curto demais para ser visto daqui
local function isInWater(character: Model): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local feetHeight = BlockSpaceModule.getFeetHeight(character, root)
	for water in waters do
		local offset = water.CFrame:PointToObjectSpace(root.Position)
		local isOver = math.abs(offset.X) <= water.Size.X / 2
			and math.abs(offset.Z) <= water.Size.Z / 2
		if not isOver then
			continue
		end

		local surface = water.Position.Y + water.Size.Y / 2
		if
			feetHeight < surface or not BlockSpaceModule.hasGroundAbove(character, root, surface)
		then
			return true
		end
	end

	return false
end

local function leave(participant: Participant)
	local wader = waders[participant]
	if not wader then
		return
	end

	waders[participant] = nil
	wader.character:SetAttribute(WaterConfig.CharacterAttribute, false)
	WalkSpeedService.release(wader.humanoid, "Water")
end

local function enter(participant: Participant, character: Model, humanoid: Humanoid)
	waders[participant] = { character = character, humanoid = humanoid }
	character:SetAttribute(WaterConfig.CharacterAttribute, true)
	WalkSpeedService.request(humanoid, "Water", WaterConfig.WalkSpeed)
	if not participant:IsA("Player") then
		return
	end

	for _, observer in enterObservers do
		observer(participant)
	end
end

local function update(participant: Participant)
	local character = CharacterModule.findAlive(participant)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid or not isInWater(character) then
		leave(participant)
		return
	end

	local wader = waders[participant]
	if wader and wader.character == character then
		return
	end

	leave(participant)
	enter(participant, character, humanoid)
end

local function checkParticipants()
	-- Sem água no mapa, só falta soltar quem ficou marcado
	if not next(waters) and not next(waders) then
		return
	end

	for _, participant in ParticipantModule.findAll() do
		update(participant)
	end
end

-- Para o corpo de um bot que vai ser retirado
function WaterService.forget(bot: Participant)
	leave(bot)
end

-- Avisa cada jogador que entra na água
function WaterService.observeEnter(observer: EnterObserver)
	table.insert(enterObservers, observer)
end

function WaterService.init()
	CollectionService:GetInstanceAddedSignal(WaterConfig.Tag):Connect(addWater)
	CollectionService:GetInstanceRemovedSignal(WaterConfig.Tag):Connect(removeWater)
	for _, water in CollectionService:GetTagged(WaterConfig.Tag) do
		addWater(water)
	end

	Players.PlayerRemoving:Connect(leave)

	task.spawn(function()
		while true do
			task.wait(WaterConfig.CheckInterval)
			checkParticipants()
		end
	end)
end

return table.freeze(WaterService)
