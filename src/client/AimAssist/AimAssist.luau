--!strict
-- Aim assist: com um inimigo perto da mira, o giro da câmera fica mais lento, acompanha o
-- movimento dele e a mira é puxada de leve para o corpo. Só age com o jogador fazendo algo: girando
-- a câmera, andando, mirando ou atirando.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimAssistAccess = require(script.Parent.AimAssistAccess)
local AimAssistConfig = require(ReplicatedStorage.Shared.AimAssistConfig)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local AimTargets = require(script.Parent.AimTargets)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)

local SETTING_NAME = "AimAssist"
local TURN = math.pi * 2
-- Mais perto que isto não há direção
local MIN_DISTANCE = 0.001
-- Em radianos: mais perto que isto da âncora não há o que puxar
local MIN_PULL_ANGLE = math.rad(0.1)

local config = AimAssistConfig.Camera
local player = Players.LocalPlayer

-- Onde o alvo estava no frame anterior, visto da câmera
type Track = { character: Model, angles: Vector2 }

local lastTurnAt = -math.huge
local track: Track? = nil

-- Na convenção do getRotation dos PlayerScripts, em radianos: X para a direita, Y para baixo.
-- Sem direção válida devolve nil: um NaN no giro travaria a câmera
local function toAngles(direction: Vector3): Vector2?
	local distance = direction.Magnitude
	-- Escrito assim para o NaN também cair aqui
	if not (distance > MIN_DISTANCE and distance < math.huge) then
		return nil
	end

	local unit = direction / distance

	return Vector2.new(math.atan2(unit.X, -unit.Z), -math.asin(math.clamp(unit.Y, -1, 1)))
end

-- Pelo caminho mais curto, porque o ângulo horizontal dá a volta
local function subtractAngles(to: Vector2, from: Vector2): Vector2
	local difference = to - from

	return Vector2.new((difference.X + math.pi) % TURN - math.pi, difference.Y)
end

-- Em cada eixo, só acompanha quem está sob a mira ou se afasta dela: seguir quem vem na direção da
-- mira a empurraria para longe. Como é só parte do movimento, nunca passa do alvo
local function filterAxis(movement: number, offset: number): number
	local isApproaching = math.abs(offset) > config.OnBodyAngle and movement * offset < 0

	return if isApproaching then 0 else movement
end

local function limitFollow(follow: Vector2, deltaTime: number): Vector2
	local limit = config.MaxFollowSpeed * math.clamp(deltaTime, 0, config.MaxFollowDeltaTime)

	return if follow.Magnitude > limit then follow.Unit * limit else follow
end

-- O zoom estreita a folga na mesma proporção em que aproxima
local function getMaxAngle(camera: Camera): number
	local baseHalf = math.tan(math.rad(config.BaseFieldOfView) / 2)
	local scale = math.tan(math.rad(camera.FieldOfView) / 2) / baseHalf

	return math.atan(math.tan(config.Angle) * math.min(scale, 1))
end

local function findTarget(camera: Camera): AimTargets.Target?
	local character = player.Character
	local team = player.Team
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not team or not humanoid or humanoid.Health <= 0 then
		return nil
	end

	if not HeldItemModule.findWeapon(character) then
		return nil
	end

	return AimTargets.findNearest({
		character = character,
		teamName = team.Name,
		origin = camera.CFrame.Position,
		direction = camera.CFrame.LookVector,
		maxDistance = config.MaxDistance,
	}, {
		maxAngle = getMaxAngle(camera),
		maxChecks = config.MaxSightChecks,
		firstChecksPerCharacter = config.FirstSightChecksPerCharacter,
	})
end

-- Quanto o alvo andou desde o frame anterior, visto da câmera. O centro do corpo serve de
-- referência, porque o ponto mais perto da mira muda quando ela gira
local function follow(camera: Camera, target: AimTargets.Target): Vector2
	local origin = camera.CFrame.Position
	local angles = toAngles(target.character:GetPivot().Position - origin)
	local previous = track
	track = if angles then { character = target.character, angles = angles } else nil
	if not angles or not previous or previous.character ~= target.character then
		return Vector2.zero
	end

	local pointAngles = toAngles(target.point - origin)
	local aimAngles = toAngles(camera.CFrame.LookVector)
	if not pointAngles or not aimAngles then
		return Vector2.zero
	end

	local movement = subtractAngles(angles, previous.angles)
	local offset = subtractAngles(pointAngles, aimAngles)

	return Vector2.new(filterAxis(movement.X, offset.X), filterAxis(movement.Y, offset.Y))
end

-- Quanto a mira é puxada neste frame. Nunca passa do ponto, nem resiste a quem está tirando a mira
local function pull(
	camera: Camera,
	target: AimTargets.Target,
	rotation: Vector2,
	maxStep: number
): Vector2
	local aimAngles = toAngles(camera.CFrame.LookVector)
	local anchorAngles = toAngles(target.anchor - camera.CFrame.Position)
	if not aimAngles or not anchorAngles then
		return Vector2.zero
	end

	local offset = subtractAngles(anchorAngles, aimAngles)
	if offset:Dot(rotation) < 0 or offset.Magnitude < MIN_PULL_ANGLE then
		return Vector2.zero
	end

	return offset.Unit * math.min(maxStep, offset.Magnitude)
end

local function isPlaying(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	return (humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0)
		or AimDownSightsState.isAiming()
		-- O gatilho, manual ou automático
		or SprintState.isActionHeld()
end

local function isTurning(rotation: Vector2): boolean
	local now = os.clock()
	if rotation.Magnitude > 0 then
		lastTurnAt = now
	end

	return now - lastTurnAt <= config.TurnGrace
end

local AimAssist = {}

-- rotation é o giro da câmera neste frame, em radianos. Chamar uma vez por frame
function AimAssist.adjust(rotation: Vector2, deltaTime: number): Vector2
	local camera = workspace.CurrentCamera
	local canAssist = config.IsEnabled and camera ~= nil and AimAssistAccess.canUse(SETTING_NAME)
	-- Chamado antes do &&, para o último giro ser sempre anotado
	local isTurningNow = isTurning(rotation)
	-- Parado de todo, nem se procura alvo. O rastro acaba junto, para a volta não compensar o que
	-- passou
	local target = if canAssist and (isTurningNow or isPlaying()) then findTarget(camera) else nil
	if not target then
		track = nil
		return rotation
	end

	local strength = if AimDownSightsState.isAiming() then config.Aiming else config.Hip
	local movement = follow(camera, target) * strength.FollowScale

	local frameTime = math.clamp(deltaTime, 0, config.MaxFollowDeltaTime)
	local turned = rotation * strength.TurnScale + limitFollow(movement, deltaTime)

	return turned + pull(camera, target, rotation, strength.PullSpeed * frameTime)
end

return table.freeze(AimAssist)
