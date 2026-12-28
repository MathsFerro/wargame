--!strict
-- Pedido de pegar uma arma. As armas em si chegam pela replicação do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local pickUpWeapon = events:WaitForChild("PickUpWeapon") :: RemoteEvent

local DroppedWeaponServiceClient = {}

function DroppedWeaponServiceClient.pickUp(part: BasePart)
	pickUpWeapon:FireServer(part)
end

return table.freeze(DroppedWeaponServiceClient)
