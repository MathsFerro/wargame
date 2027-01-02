--!strict
-- Entrada dos arremessáveis no client: toque ou clique com o item na mão, a linha enquanto ele
-- está nela, e as granadas e explosões de todos.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local ExplosionEffect = require(script.Parent.ExplosionEffect)
local ExplosionSound = require(script.Parent.ExplosionSound)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ThrowSound = require(script.Parent.ThrowSound)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableProjectiles = require(script.Parent.ThrowableProjectiles)
local ThrowableServiceClient = require(script.Parent.ThrowableServiceClient)
local ThrowableTrajectoryModule =
	require(ReplicatedStorage.Shared.Modules.ThrowableTrajectoryModule)
local TrajectoryLine = require(script.Parent.TrajectoryLine)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

-- Depois da câmera, para a linha usar a visão do quadro atual
local RENDER_STEP_NAME = "TrajectoryLine"

local player = Players.LocalPlayer
local line = TrajectoryLine.new()

local nextThrowTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: RBXScriptConnection } = {}

-- O personagem, a cabeça e a direção de quem pode arremessar agora: vivo e com unidade
local function findThrower(throwableId: string): (Model?, BasePart?, Vector3)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local head = character and character:FindFirstChild("Head")
	local count = ThrowableServiceClient.getCount(throwableId)
	if not camera or not character or not humanoid or humanoid.Health <= 0 then
		return nil, nil, Vector3.zero
	end
	if not head or not head:IsA("BasePart") or not count or count <= 0 then
		return nil, nil, Vector3.zero
	end

	return character, head, camera.CFrame.LookVector
end

local function throw(throwableId: string)
	local now = os.clock()
	if ActionLock.isLocked() or LadderState.isClimbing() or now < nextThrowTime then
		return
	end

	local character, head, direction = findThrower(throwableId)
	if not character or not head then
		return
	end

	local origin = ThrowableTrajectoryModule.getOrigin(character, head, direction)
	nextThrowTime = now + ThrowableConfig.ThrowInterval
	SprintState.interrupt()
	ViewModelHands.throw(ThrowableConfig.Animation.Duration)
	ThrowableServiceClient.throw(origin, direction)
end

local function findHeldThrowable(): ThrowableConfig.Throwable?
	for tool in toolConnections do
		return ThrowableConfig.Throwables[tool.Name]
	end

	return nil
end

local function updateLine()
	local throwable = findHeldThrowable()
	-- Na escada o item fica na mão, sem arremesso nem linha
	if not throwable or LadderState.isClimbing() then
		line:hide()
		return
	end

	local character, head, direction = findThrower(throwable.Id)
	if not character or not head then
		line:hide()
		return
	end

	if not line:tryRefresh(head.Position, direction) then
		return
	end

	local origin = ThrowableTrajectoryModule.getOrigin(character, head, direction)
	local velocity = ThrowableTrajectoryModule.getVelocity(direction)
	line:show(origin, velocity, throwable.FuseDuration)
end

local function watchTool(child: Instance)
	if not child:IsA("Tool") or not ThrowableConfig.Throwables[child.Name] then
		return
	end
	if toolConnections[child] then
		return
	end

	nextThrowTime = math.max(nextThrowTime, os.clock() + ThrowableConfig.DrawDuration)
	toolConnections[child] = child.Activated:Connect(function()
		throw(child.Name)
	end)
end

local function unwatchTool(child: Instance)
	local connection = toolConnections[child]
	if connection then
		connection:Disconnect()
		toolConnections[child] = nil
	end
end

local function stopWatchingCharacter()
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)

	for tool in toolConnections do
		unwatchTool(tool)
	end
end

local function watchCharacter(character: Model)
	stopWatchingCharacter()

	table.insert(characterConnections, character.ChildAdded:Connect(watchTool))
	table.insert(characterConnections, character.ChildRemoved:Connect(unwatchTool))

	for _, child in character:GetChildren() do
		watchTool(child)
	end
end

ThrowableServiceClient.onThrown(function(flight)
	ThrowableProjectiles.add(flight)
	ThrowSound.play(flight.Position)
end)
ThrowableServiceClient.onExploded(function(flightId, position, throwableId)
	ThrowableProjectiles.remove(flightId)
	-- A nuvem de fumaça é desenhada pelo client/Smoke, a partir do objeto que o server replica
	local throwable = ThrowableConfig.Throwables[throwableId]
	if position and throwable.FuseEffect == "Explosion" then
		ExplosionEffect.play(position)
		ExplosionSound.play(position)
	end
end)

RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, updateLine)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
