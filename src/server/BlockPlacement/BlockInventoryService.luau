--!strict
-- Estoque de blocos de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

-- isReset marca o estoque do nascimento (ou o estado inicial), que não é ganho nem gasto
export type CountObserver = (player: Player, count: number, limit: number, isReset: boolean) -> ()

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

local function setCount(player: Player, state: PlayerState, count: number, isReset: boolean?)
	local newCount = math.min(count, getLimit(player))
	-- O nascimento avisa mesmo sem mudança: o client precisa saber que é um estoque novo
	if newCount == state.count and not isReset then
		return
	end

	state.count = newCount
	if countObserver then
		countObserver(player, state.count, getLimit(player), isReset == true)
	end
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { count = 0 }
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function()
		setCount(player, state, BlockPlacementConfig.StartingCount, true)
	end)

	if player.Character then
		setCount(player, state, BlockPlacementConfig.StartingCount, true)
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
		observer(player, state.count, getLimit(player), true)
	end
end

function BlockInventoryService.getCount(player: Player): number
	local state = states[player]

	return if state then state.count else 0
end

-- Troca o estoque do nascimento pelo que o jogador tinha. Não é ganho nem gasto
function BlockInventoryService.restore(player: Player, count: number)
	local state = states[player]
	if state then
		setCount(player, state, count, true)
	end
end

-- Se não cabe mais terra. Quem não tem estoque conta como cheio
function BlockInventoryService.isFull(player: Player): boolean
	local state = states[player]

	return state == nil or state.count >= getLimit(player)
end

-- O que passar do limite é perdido
function BlockInventoryService.add(player: Player, amount: number)
	local state = states[player]
	if state then
		setCount(player, state, state.count + amount)
	end
end

-- Gasta a terra de uma construção. Retorna false, sem gastar nada, se não houver o bastante
function BlockInventoryService.spend(player: Player, amount: number): boolean
	local state = states[player]
	if not state or state.count < amount then
		return false
	end

	setCount(player, state, state.count - amount)

	return true
end

return table.freeze(BlockInventoryService)
