--!strict
-- Entrada dos Remotes da arma: valida os argumentos e delega ao WeaponService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local LadderService = require(script.Parent.Parent.Ladder.LadderService)
local SegmentModule = require(ReplicatedStorage.Shared.Modules.SegmentModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)
local WeaponSoundConfig = require(ReplicatedStorage.Shared.WeaponSoundConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local cancelReload = events:WaitForChild("CancelReload") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent
local shotEffect = events:WaitForChild("ShotEffect") :: UnreliableRemoteEvent

-- O clarão, o rastro e o impacto ficam todos no trajeto: basta medir a distância até ele
local EFFECT_REACH = math.max(
	ShotEffectConfig.MuzzleFlash.MaxDistance,
	ShotEffectConfig.Tracer.MaxDistance,
	ShotEffectConfig.Impact.MaxDistance
) + ShotEffectConfig.ServerReachMargin

-- nil sem personagem ou com o corpo destruído, como na queda do mapa. O de quem morreu fica parado
-- no local da morte, onde está a câmera dele
local function findBodyPosition(player: Player): Vector3?
	local character = player.Character
	local rootPart = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not rootPart or not rootPart:IsA("BasePart") or not rootPart:IsDescendantOf(workspace) then
		return nil
	end

	return rootPart.Position
end

-- Sem o corpo não se sabe onde está a câmera (a aérea, por exemplo), e o alcance do Sound decide
local function canHearShot(player: Player, source: Vector3?, reach: number): boolean
	local position = findBodyPosition(player)
	if not source or not position then
		return true
	end

	return (position - source).Magnitude <= reach
end

-- Quem atirou já ouviu o próprio tiro no client, sem esperar o server
local function broadcastShot(shooter: Player)
	local character = shooter.Character
	local weapon = if character then HeldItemModule.findWeapon(character) else nil
	if not weapon then
		return
	end

	local source = findBodyPosition(shooter)
	local maxDistance = weapon.ShootSoundMaxDistance or WeaponSoundConfig.Kinds.Shoot.MaxDistance
	local reach = maxDistance + WeaponSoundConfig.ServerReachMargin
	for _, player in Players:GetPlayers() do
		if player ~= shooter and canHearShot(player, source, reach) then
			weaponSound:FireClient(player, character, weapon.Id, "Shoot")
		end
	end
end

-- Sem personagem não há posição, e o client filtra pela câmera
local function isWithinEffectReach(
	player: Player,
	origin: Vector3,
	impacts: { ShotEffectConfig.ShotImpact }
): boolean
	local character = player.Character
	if not character then
		return true
	end

	local position = character:GetPivot().Position
	for _, impact in impacts do
		if SegmentModule.distanceTo(position, origin, impact.EndPoint) <= EFFECT_REACH then
			return true
		end
	end

	return false
end

-- Quem atirou já previu o efeito no próprio client. Com o desvio, só o server sabe onde a bala parou
local function broadcastShotEffect(shooter: Player, origin: Vector3, trace: WeaponService.Trace)
	local weaponNetId = table.find(ShotEffectConfig.NetWeaponIds, trace.WeaponId)
	local endPoints, surfaceNetIds, normals = {}, {}, {}
	for index, impact in trace.Impacts do
		-- Sem impacto, o client não usa a normal
		local hasImpact = ShotEffectConfig.Impact.Styles[impact.Surface] ~= nil
		endPoints[index] = impact.EndPoint
		surfaceNetIds[index] = table.find(ShotEffectConfig.NetSurfaces, impact.Surface)
		normals[index] = if hasImpact then impact.Normal else Vector3.zero
	end

	for _, player in Players:GetPlayers() do
		local isPredicted = player == shooter and not WeaponConfig.Spread.IsEnabled
		if not isPredicted and isWithinEffectReach(player, origin, trace.Impacts) then
			shotEffect:FireClient(
				player,
				shooter,
				weaponNetId,
				origin,
				endPoints,
				surfaceNetIds,
				normals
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
	if response.Success then
		weaponSound:FireAllClients(player.Character, weaponId, "StopReload")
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

WeaponService.observeReloadCycle(function(player, weaponId)
	weaponSound:FireAllClients(player.Character, weaponId, "Reload")
end)

WeaponService.observeReloadInterrupt(function(player, weaponId)
	weaponSound:FireAllClients(player.Character, weaponId, "StopReload")
end)

WeaponService.observeAmmo(function(player, weaponId, ammo, isReloading)
	ammoChanged:FireClient(player, weaponId, ammo, isReloading)
end)
