--!strict
-- Entrada dos Remotes da arma: valida os argumentos e delega ao WeaponService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local LadderService = require(script.Parent.Parent.Ladder.LadderService)
local ShotBroadcast = require(script.Parent.ShotBroadcast)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local cancelReload = events:WaitForChild("CancelReload") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent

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

	if response.Trace then
		ShotBroadcast.sendShot(player, origin, response.Trace)
	end
	if response.Hits then
		CombatFeedbackService.reportHits(player, response.Hits)
	end
end)

reloadWeapon.OnServerEvent:Connect(function(player: Player)
	WeaponService.reload(player)
end)

-- Limita quem alterna recarga e cancelamento para encher os outros de avisos de som
local lastCancelTimes: { [Player]: number } = {}

-- O som da recarga acaba para todos junto com ela
local function stopReload(player: Player): boolean
	local response, weaponId = WeaponService.cancelReload(player)
	if response.Success and weaponId then
		ShotBroadcast.sendStopReload(player, weaponId)
	end

	return response.Success
end

cancelReload.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - (lastCancelTimes[player] or 0) < WeaponConfig.Server.MinReloadCancelInterval then
		return
	end

	if stopReload(player) then
		lastCancelTimes[player] = now
	end
end)

-- Na escada a recarga é cancelada, como ao guardar a arma, e a do pente vazio recomeça na saída
LadderService.observeEnter(stopReload)
LadderService.observeExit(WeaponService.reloadIfEmpty)

Players.PlayerRemoving:Connect(function(player)
	lastCancelTimes[player] = nil
end)

WeaponService.observeReloadCycle(ShotBroadcast.sendReload)
WeaponService.observeReloadInterrupt(ShotBroadcast.sendStopReload)

WeaponService.observeAmmo(function(player, weaponId, ammo, isReloading)
	ammoChanged:FireClient(player, weaponId, ammo, isReloading)
end)
