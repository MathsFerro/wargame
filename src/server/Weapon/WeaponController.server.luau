--!strict
-- Entrada dos Remotes da arma: valida os argumentos e delega ao WeaponService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local SegmentModule = require(ReplicatedStorage.Shared.Modules.SegmentModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local cancelReload = events:WaitForChild("CancelReload") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent
local shotEffect = events:WaitForChild("ShotEffect") :: UnreliableRemoteEvent

-- O clarão, o rastro e o impacto ficam todos no trajeto: basta medir a distância até ele
local EFFECT_REACH = math.max(
	ShotEffectConfig.MuzzleFlash.MaxDistance,
	ShotEffectConfig.Tracer.MaxDistance,
	ShotEffectConfig.Impact.MaxDistance
) + ShotEffectConfig.ServerReachMargin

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

-- Sem personagem não há posição, e o client filtra pela câmera
local function isWithinEffectReach(player: Player, from: Vector3, to: Vector3): boolean
	local character = player.Character
	if not character then
		return true
	end

	local position = character:GetPivot().Position

	return SegmentModule.distanceTo(position, from, to) <= EFFECT_REACH
end

-- Inclui quem atirou, que só sabe pelo server onde a bala parou
local function broadcastShotEffect(shooter: Player, origin: Vector3, trace: WeaponService.Trace)
	local weaponNetId = table.find(ShotEffectConfig.NetWeaponIds, trace.WeaponId)
	local surfaceNetId = table.find(ShotEffectConfig.NetSurfaces, trace.Surface)
	-- Sem impacto, o client não usa a normal
	local hasImpact = ShotEffectConfig.Impact.Styles[trace.Surface] ~= nil
	local normal = if hasImpact then trace.Normal else nil

	for _, player in Players:GetPlayers() do
		if isWithinEffectReach(player, origin, trace.EndPoint) then
			shotEffect:FireClient(
				player,
				shooter,
				weaponNetId,
				origin,
				trace.EndPoint,
				surfaceNetId,
				normal
			)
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
	if response.Trace then
		broadcastShotEffect(player, origin, response.Trace)
	end
	if response.HasHit then
		hitConfirmed:FireClient(player, response.IsHeadshot, response.HasEliminated)
	end
	if response.HasEliminated then
		eliminationConfirmed:FireClient(player)
	end
end)

reloadWeapon.OnServerEvent:Connect(function(player: Player)
	WeaponService.reload(player)
end)

-- Limita quem alterna recarga e cancelamento para encher os outros de avisos de som
local lastCancelTimes: { [Player]: number } = {}

cancelReload.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - (lastCancelTimes[player] or 0) < WeaponConfig.Server.MinReloadCancelInterval then
		return
	end

	local response, weaponId = WeaponService.cancelReload(player)
	if not response.Success then
		return
	end

	lastCancelTimes[player] = now
	weaponSound:FireAllClients(player.Character, weaponId, "StopReload")
end)

Players.PlayerRemoving:Connect(function(player)
	lastCancelTimes[player] = nil
end)

WeaponService.observeReloadStart(function(player, weaponId)
	weaponSound:FireAllClients(player.Character, weaponId, "Reload")
end)

WeaponService.observeAmmo(function(player, weaponId, ammo, isReloading)
	ammoChanged:FireClient(player, weaponId, ammo, isReloading)
end)
