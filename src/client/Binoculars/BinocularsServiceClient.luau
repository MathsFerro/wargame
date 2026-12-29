--!strict
-- Comunicação do binóculo com o server: o aperto e a mira vão, as marcações voltam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setBinocularsHeld = events:WaitForChild("SetBinocularsHeld") :: RemoteEvent
local binocularsAim = events:WaitForChild("BinocularsAim") :: UnreliableRemoteEvent
local markCompleted = events:WaitForChild("BinocularsMarkCompleted") :: RemoteEvent
local enemyMarked = events:WaitForChild("EnemyMarked") :: RemoteEvent

local BinocularsServiceClient = {}

function BinocularsServiceClient.setHeld(isHeld: boolean)
	setBinocularsHeld:FireServer(isHeld)
end

function BinocularsServiceClient.sendAim(direction: Vector3)
	binocularsAim:FireServer(direction)
end

-- A própria barra encheu no server, com ou sem alguém marcado
function BinocularsServiceClient.onMarkCompleted(callback: () -> ())
	markCompleted.OnClientEvent:Connect(callback)
end

-- O time marcou um inimigo. O alvo pode não ter chegado a este client
function BinocularsServiceClient.onEnemyMarked(callback: (target: Model) -> ())
	enemyMarked.OnClientEvent:Connect(function(target: unknown)
		if typeof(target) == "Instance" and target:IsA("Model") then
			callback(target)
		end
	end)
end

return table.freeze(BinocularsServiceClient)
