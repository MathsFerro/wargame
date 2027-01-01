--!strict
-- Acompanha quem carrega uma bandeira: avisa quando ele não pode mais carregá-la (morte, reset,
-- troca de time ou corpo removido) e guarda o último lugar em que esteve. A saída do servidor é
-- tratada pelo FlagService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

type Participant = ParticipantModule.Participant

type State = {
	participant: Participant,
	_character: Model,
	_team: Team?,
	_position: Vector3,
	_onLost: () -> (),
	_connections: { RBXScriptConnection },
}

local FlagCarrier = {}
FlagCarrier.__index = FlagCarrier

export type FlagCarrier = typeof(setmetatable({} :: State, FlagCarrier))

local function findRootPosition(character: Model): Vector3?
	local root = character:FindFirstChild("HumanoidRootPart")

	return if root and root:IsA("BasePart") then root.Position else nil
end

-- A troca do corpo e, no jogador, a do time. O bot nunca troca de time
local function observeParticipant(
	participant: Participant,
	onLost: () -> (),
	check: () -> ()
): { RBXScriptConnection }
	if participant:IsA("Player") then
		return {
			participant.CharacterRemoving:Connect(function()
				onLost()
			end),
			participant:GetPropertyChangedSignal("Team"):Connect(check),
		}
	end

	return { participant:GetPropertyChangedSignal("Value"):Connect(check) }
end

function FlagCarrier.new(participant: Participant, character: Model, onLost: () -> ()): FlagCarrier
	local self = setmetatable({
		participant = participant,
		_character = character,
		_team = ParticipantModule.getTeam(participant),
		_position = findRootPosition(character) or Vector3.zero,
		_onLost = onLost,
		_connections = {} :: { RBXScriptConnection },
	}, FlagCarrier)

	local function check()
		self:check()
	end

	self._connections = observeParticipant(participant, onLost, check)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		table.insert(self._connections, humanoid.Died:Connect(onLost))
	end
	table.insert(self._connections, character.AncestryChanged:Connect(check))

	return self
end

-- Cobre também o que mudou antes de as conexões existirem
function FlagCarrier.check(self: FlagCarrier)
	local humanoid = self._character:FindFirstChildOfClass("Humanoid")
	if
		ParticipantModule.getCharacter(self.participant) ~= self._character
		or not self._character:IsDescendantOf(workspace)
		or ParticipantModule.getTeam(self.participant) ~= self._team
		or not humanoid
		or humanoid.Health <= 0
	then
		self._onLost()
	end
end

-- Uma vez por frame: na queda do mapa, o corpo some antes do aviso
function FlagCarrier.track(self: FlagCarrier)
	self._position = findRootPosition(self._character) or self._position
end

function FlagCarrier.getPosition(self: FlagCarrier): Vector3
	return findRootPosition(self._character) or self._position
end

function FlagCarrier.Destroy(self: FlagCarrier)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return FlagCarrier
