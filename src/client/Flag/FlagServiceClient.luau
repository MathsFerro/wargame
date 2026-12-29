--!strict
-- Avisa o server do começo e do fim de cada toque. As bandeiras chegam pela replicação do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setFlagHeld = events:WaitForChild("SetFlagHeld") :: RemoteEvent

local FlagServiceClient = {}

function FlagServiceClient.setHeld(teamName: string, isHeld: boolean)
	setFlagHeld:FireServer(teamName, isHeld)
end

return table.freeze(FlagServiceClient)
