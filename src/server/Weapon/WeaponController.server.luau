--!strict
-- Entrada dos Remotes da arma: valida os argumentos e delega ao WeaponService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent

-- Quem atirou já ouviu o próprio tiro no client, sem esperar o server
local function broadcastShot(shooter: Player)
	local character = shooter.Character
	local weapon = if character then HeldItemModule.findWeapon(character) else nil
	if not weapon then
		return
	end

	for _, player in Players:GetPlayers() do
		if player ~= shooter then
			weaponSound:FireClient(player, character, weapon.Id, "Shoot")
		end
	end
end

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
	if not response.Success then
		return
	end

	broadcastShot(player)
	if response.HasHit then
		hitConfirmed:FireClient(player)
	end
end)

reloadWeapon.OnServerEvent:Connect(function(player: Player)
	WeaponService.reload(player)
end)

WeaponService.observeReloadStart(function(player, weaponId)
	weaponSound:FireAllClients(player.Character, weaponId, "Reload")
end)

WeaponService.observeAmmo(function(player, weaponId, ammo, isReloading)
	ammoChanged:FireClient(player, weaponId, ammo, isReloading)
end)
