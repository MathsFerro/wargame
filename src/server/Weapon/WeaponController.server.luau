--!strict
-- Entrada dos Remotes da arma: valida os argumentos e delega ao WeaponService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VectorModule = require(script.Parent.Parent.Modules.VectorModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent

fireWeapon.OnServerEvent:Connect(function(player: Player, origin: unknown, direction: unknown)
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return
	end

	if not VectorModule.isFinite(origin) or not VectorModule.isFinite(direction) then
		return
	end

	if math.abs(direction.Magnitude - 1) > WeaponConfig.Server.DirectionTolerance then
		return
	end

	local response = WeaponService.fire(player, origin, direction)
	if response.Success and response.HasHit then
		hitConfirmed:FireClient(player)
	end
end)

reloadWeapon.OnServerEvent:Connect(function(player: Player)
	WeaponService.reload(player)
end)

WeaponService.observeAmmo(function(player, weaponId, ammo, isReloading)
	ammoChanged:FireClient(player, weaponId, ammo, isReloading)
end)
