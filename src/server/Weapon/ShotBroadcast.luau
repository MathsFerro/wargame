--!strict
-- Leva aos clients os efeitos e os sons dos tiros e das recargas, de jogadores e de bots, só até quem
-- pode percebê-los.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local SegmentModule = require(ReplicatedStorage.Shared.Modules.SegmentModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponSoundConfig = require(ReplicatedStorage.Shared.WeaponSoundConfig)

type Participant = ParticipantModule.Participant

local events = ReplicatedStorage:WaitForChild("Events")
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent
local shotEffect = events:WaitForChild("ShotEffect") :: UnreliableRemoteEvent

local ShotBroadcast = {}

-- O clarão, o rastro e o impacto ficam todos no trajeto: basta medir a distância até ele
local EFFECT_REACH = math.max(
	ShotEffectConfig.MuzzleFlash.MaxDistance,
	ShotEffectConfig.Tracer.MaxDistance,
	ShotEffectConfig.Impact.MaxDistance
) + ShotEffectConfig.ServerReachMargin

-- nil sem personagem ou com o corpo destruído, como na queda do mapa. O de quem morreu fica parado
-- no local da morte, onde está a câmera dele
local function findBodyPosition(participant: Participant): Vector3?
	local character = ParticipantModule.getCharacter(participant)
	local rootPart = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not rootPart or not rootPart:IsA("BasePart") or not rootPart:IsDescendantOf(workspace) then
		return nil
	end

	return rootPart.Position
end

-- Sem o corpo não se sabe onde está a câmera (a aérea, por exemplo), e o alcance do Sound decide
local function canHear(player: Player, source: Vector3?, reach: number): boolean
	local position = findBodyPosition(player)
	if not source or not position then
		return true
	end

	return (position - source).Magnitude <= reach
end

-- Quem atirou já ouviu o próprio tiro no client, sem esperar o server
local function sendShotSound(shooter: Player)
	local character = shooter.Character
	local weapon = if character then HeldItemModule.findWeapon(character) else nil
	if not weapon then
		return
	end

	local source = findBodyPosition(shooter)
	local maxDistance = weapon.ShootSoundMaxDistance or WeaponSoundConfig.Kinds.Shoot.MaxDistance
	local reach = maxDistance + WeaponSoundConfig.ServerReachMargin
	for _, player in Players:GetPlayers() do
		if player ~= shooter and canHear(player, source, reach) then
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
local function sendShotEffect(
	shooter: Participant,
	origin: Vector3,
	trace: ShotEffectConfig.ShotTrace
)
	local weaponNetId = table.find(ShotEffectConfig.NetWeaponIds, trace.WeaponId)
	local endPoints, surfaceNetIds, normals = {}, {}, {}
	for index, impact in trace.Impacts do
		-- Sem impacto, o client não usa a normal
		local hasImpact = ShotEffectConfig.Impact.Styles[impact.Surface] ~= nil
		endPoints[index] = impact.EndPoint
		surfaceNetIds[index] = table.find(ShotEffectConfig.NetSurfaces, impact.Surface)
		normals[index] = if hasImpact then impact.Normal else Vector3.zero
	end

	local hasPrediction = shooter:IsA("Player") and not WeaponConfig.Spread.IsEnabled
	for _, player in Players:GetPlayers() do
		local isPredicted = hasPrediction and player.UserId == ParticipantModule.getId(shooter)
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

-- O som do tiro de um bot sai no client junto com o efeito, para não dobrar os avisos
function ShotBroadcast.sendShot(
	shooter: Participant,
	origin: Vector3,
	trace: ShotEffectConfig.ShotTrace
)
	if shooter:IsA("Player") then
		sendShotSound(shooter)
	end
	sendShotEffect(shooter, origin, trace)
end

function ShotBroadcast.sendReload(player: Player, weaponId: string)
	weaponSound:FireAllClients(player.Character, weaponId, "Reload")
end

function ShotBroadcast.sendStopReload(player: Player, weaponId: string)
	weaponSound:FireAllClients(player.Character, weaponId, "StopReload")
end

-- São muitos bots recarregando ao mesmo tempo: só quem está perto é avisado
function ShotBroadcast.sendBotReload(bot: Participant, weaponId: string)
	local character = ParticipantModule.getCharacter(bot)
	local source = findBodyPosition(bot)
	local reach = WeaponSoundConfig.Kinds.Reload.MaxDistance + WeaponSoundConfig.ServerReachMargin
	for _, player in Players:GetPlayers() do
		if canHear(player, source, reach) then
			weaponSound:FireClient(player, character, weaponId, "Reload")
		end
	end
end

return table.freeze(ShotBroadcast)
