--!strict
-- Comunicação das obras com o server. Só diz em qual o jogador bate; o ritmo e os hits são de lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setHammering = events:WaitForChild("SetHammering") :: RemoteEvent

local ConstructionSiteServiceClient = {}

-- nil para de bater
function ConstructionSiteServiceClient.setHammering(site: BasePart?)
	setHammering:FireServer(site)
end

return table.freeze(ConstructionSiteServiceClient)
