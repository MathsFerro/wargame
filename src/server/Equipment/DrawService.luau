--!strict
-- Tempo de saque: registra quando o item atual de cada jogador apareceu na mão.

local Players = game:GetService("Players")

type PlayerState = {
	character: Model?,
	drawnAt: number,
	characterConnection: RBXScriptConnection?,
	itemConnections: { RBXScriptConnection },
}

local states: { [Player]: PlayerState } = {}

local DrawService = {}

local function disconnectItems(state: PlayerState)
	for _, connection in state.itemConnections do
		connection:Disconnect()
	end
	table.clear(state.itemConnections)
end

-- Nascer, equipar e guardar uma Tool trocam o item na mão, e cada troca reinicia o saque
local function watchCharacter(state: PlayerState, character: Model)
	disconnectItems(state)
	state.character = character
	state.drawnAt = os.clock()

	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			state.drawnAt = os.clock()
		end
	end

	table.insert(state.itemConnections, character.ChildAdded:Connect(onChildChanged))
	table.insert(state.itemConnections, character.ChildRemoved:Connect(onChildChanged))
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { drawnAt = 0, itemConnections = {} }
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		watchCharacter(state, character)
	end)

	if player.Character then
		watchCharacter(state, player.Character)
	end
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	disconnectItems(state)
	if state.characterConnection then
		state.characterConnection:Disconnect()
	end
end

function DrawService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

-- Um personagem ainda não registrado conta como não sacado
function DrawService.isDrawn(player: Player, character: Model, minimumAge: number): boolean
	local state = states[player]
	if not state or state.character ~= character then
		return false
	end

	return os.clock() - state.drawnAt >= minimumAge
end

return table.freeze(DrawService)
