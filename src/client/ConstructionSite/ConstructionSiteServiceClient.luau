--!strict
-- Comunicação do martelo com o server. Só diz em qual obra ou construção danificada o jogador bate; o
-- ritmo e os hits são de lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setHammering = events:WaitForChild("SetHammering") :: RemoteEvent

local ConstructionSiteServiceClient = {}

-- nil para de bater
function ConstructionSiteServiceClient.setHammering(target: BasePart?)
	setHammering:FireServer(target)
end

return table.freeze(ConstructionSiteServiceClient)
