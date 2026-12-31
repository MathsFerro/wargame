--!strict
-- Único dono do Humanoid.WalkSpeed. Cada origem pede a própria velocidade, e sair de uma não
-- apaga a das outras.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)

export type Source =
	"Aim"
	| "BarbedWire"
	| "Crouch"
	| "HeldWeapon"
	| "Ladder"
	| "Lean"
	| "Sprint"
	| "Water"

local requests: { [Humanoid]: { [Source]: number } } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}

local WalkSpeedService = {}

-- Com mais de um pedido, vale o mais lento
local function apply(humanoid: Humanoid)
	local lowest: number? = nil
	for _, speed in requests[humanoid] or {} do
		lowest = if lowest then math.min(lowest, speed) else speed
	end

	humanoid.WalkSpeed = lowest or MovementConfig.NormalWalkSpeed
end

function WalkSpeedService.request(humanoid: Humanoid, source: Source, speed: number)
	local speeds = requests[humanoid] or {}
	speeds[source] = speed
	requests[humanoid] = speeds
	apply(humanoid)
end

-- Quem pede deve liberar também na morte e na remoção do personagem
function WalkSpeedService.release(humanoid: Humanoid, source: Source)
	local speeds = requests[humanoid]
	if not speeds or not speeds[source] then
		return
	end

	speeds[source] = nil
	if next(speeds) == nil then
		requests[humanoid] = nil
	end
	apply(humanoid)
end

-- O personagem nasce com a velocidade do Roblox, e não com a do config
local function onCharacterAdded(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	apply(humanoid)
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	characterConnections[player] = player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

local function removePlayer(player: Player)
	local connection = characterConnections[player]
	if not connection then
		return
	end

	characterConnections[player] = nil
	connection:Disconnect()
end

function WalkSpeedService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(WalkSpeedService)
