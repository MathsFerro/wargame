--!strict
-- Comunicação da arma com o server. Só envia a intenção; o resultado vem dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent

local WeaponServiceClient = {}

function WeaponServiceClient.fire(origin: Vector3, direction: Vector3)
	fireWeapon:FireServer(origin, direction)
end

function WeaponServiceClient.reload()
	reloadWeapon:FireServer()
end

function WeaponServiceClient.onAmmoChanged(callback: (
	weaponId: string,
	ammo: number,
	isReloading: boolean
) -> ())
	ammoChanged.OnClientEvent:Connect(callback)
end

function WeaponServiceClient.onHitConfirmed(callback: () -> ())
	hitConfirmed.OnClientEvent:Connect(callback)
end

return table.freeze(WeaponServiceClient)
