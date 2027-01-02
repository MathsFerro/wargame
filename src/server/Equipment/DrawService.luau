--!strict
-- Tempo de saque: registra quando o item atual de cada jogador apareceu na mão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)

type PlayerState = {
	character: Model?,
	heldTool: Tool?, -- a que estava na mão em drawnAt; nil com as mãos vazias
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

local function registerDraw(state: PlayerState, character: Model)
	state.heldTool = character:FindFirstChildWhichIsA("Tool")
	state.drawnAt = os.clock()
end

-- Nascer, equipar e guardar uma Tool trocam o item na mão, e cada troca reinicia o saque
local function watchCharacter(state: PlayerState, character: Model)
	disconnectItems(state)
	state.character = character
	registerDraw(state, character)

	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			registerDraw(state, character)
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

-- Um personagem ainda não registrado conta como não sacado. O item também: o aviso da troca chega
-- depois dela, e um pedido no meio usaria o item novo com o horário do anterior. Em uma escada o item
-- fica na mão, mas só conta como sacado para quem passa isUsableOnLadder (arma e martelo): é o que
-- recusa as demais ações com item
function DrawService.isDrawn(
	player: Player,
	character: Model,
	minimumAge: number,
	isUsableOnLadder: boolean?
): boolean
	local state = states[player]
	if not state or state.character ~= character then
		return false
	end
	if not isUsableOnLadder and character:GetAttribute(LadderConfig.CharacterAttribute) then
		return false
	end
	if state.heldTool ~= character:FindFirstChildWhichIsA("Tool") then
		return false
	end

	return os.clock() - state.drawnAt >= minimumAge
end

return table.freeze(DrawService)
