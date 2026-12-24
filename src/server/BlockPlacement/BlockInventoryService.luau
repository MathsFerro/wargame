--!strict
-- Estoque de blocos de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

export type CountObserver = (player: Player, count: number, limit: number) -> ()

type PlayerState = {
	count: number,
	characterConnection: RBXScriptConnection?,
}

local states: { [Player]: PlayerState } = {}
local countObserver: CountObserver? = nil

local BlockInventoryService = {}

-- Por jogador, para um limite comprado no futuro não mudar quem usa o estoque
local function getLimit(_player: Player): number
	return BlockPlacementConfig.CarryLimit
end

local function setCount(player: Player, state: PlayerState, count: number)
	state.count = math.min(count, getLimit(player))
	if countObserver then
		countObserver(player, state.count, getLimit(player))
	end
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { count = 0 }
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function()
		setCount(player, state, BlockPlacementConfig.StartingCount)
	end)

	if player.Character then
		setCount(player, state, BlockPlacementConfig.StartingCount)
	end
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	if state.characterConnection then
		state.characterConnection:Disconnect()
	end
end

function BlockInventoryService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

-- Também informa o estado de quem já entrou, para não depender da ordem dos scripts
function BlockInventoryService.observeCount(observer: CountObserver)
	countObserver = observer

	for player, state in states do
		observer(player, state.count, getLimit(player))
	end
end

-- O que passar do limite é perdido
function BlockInventoryService.add(player: Player, amount: number)
	local state = states[player]
	if state then
		setCount(player, state, state.count + amount)
	end
end

-- Gasta um bloco. Retorna false se não houver nenhum
function BlockInventoryService.spend(player: Player): boolean
	local state = states[player]
	if not state or state.count <= 0 then
		return false
	end

	setCount(player, state, state.count - 1)

	return true
end

return table.freeze(BlockInventoryService)
