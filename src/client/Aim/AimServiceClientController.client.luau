--!strict
-- Entrada da mira no client: envia a própria inclinação e posa os personagens de todos.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AimPose = require(script.Parent.AimPose)
local AimServiceClient = require(script.Parent.AimServiceClient)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)

local settings = CameraConfig.AimPitch

type Watched = {
	pose: AimPose.AimPose?,
	connections: { RBXScriptConnection },
}

local localPlayer = Players.LocalPlayer
local watchedPlayers: { [Player]: Watched } = {}
-- Pelo personagem: cada vida de um bot tem um novo
local watchedBots: { [Instance]: Watched } = {}

local function clearPose(watched: Watched)
	if watched.pose then
		watched.pose:Destroy()
		watched.pose = nil
	end
end

local function startPose(player: Player, watched: Watched, character: Model)
	clearPose(watched)

	local pose = AimPose.new(character)
	if not pose then
		return
	end

	-- O jogador pode ter saído ou renascido durante a espera
	if watchedPlayers[player] ~= watched or player.Character ~= character then
		pose:Destroy()
		return
	end

	watched.pose = pose
end

local function watchPlayer(player: Player)
	if watchedPlayers[player] then
		return
	end

	local watched: Watched = { connections = {} }
	watchedPlayers[player] = watched
	watched.connections = {
		player.CharacterAdded:Connect(function(character)
			startPose(player, watched, character)
		end),
		player.CharacterRemoving:Connect(function()
			clearPose(watched)
		end),
	}

	if player.Character then
		task.spawn(startPose, player, watched, player.Character)
	end
end

local function unwatchPlayer(player: Player)
	local watched = watchedPlayers[player]
	if not watched then
		return
	end

	watchedPlayers[player] = nil
	for _, connection in watched.connections do
		connection:Disconnect()
	end
	clearPose(watched)
end

local function watchBot(character: Instance)
	if watchedBots[character] then
		return
	end

	local watched: Watched = { connections = {} }
	watchedBots[character] = watched
	local pose = AimPose.new(character :: Model)
	-- O corpo pode ter sido retirado durante a espera
	if pose and watchedBots[character] ~= watched then
		pose:Destroy()
		return
	end
	watched.pose = pose
end

local function unwatchBot(character: Instance)
	local watched = watchedBots[character]
	if watched then
		watchedBots[character] = nil
		clearPose(watched)
	end
end

local function getCameraPitch(): number
	local camera = workspace.CurrentCamera
	if not camera then
		return 0
	end

	local pitch = math.asin(math.clamp(camera.CFrame.LookVector.Y, -1, 1))

	return math.clamp(pitch, -settings.MaxAngle, settings.MaxAngle)
end

local function getPublishedPitch(character: Instance?): number
	local pitch = if character then character:GetAttribute(settings.AttributeName) else nil

	return if typeof(pitch) == "number" then pitch else 0
end

local function isAlive(player: Player): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil

	return humanoid ~= nil and humanoid.Health > 0
end

-- A própria inclinação vem da câmera, sem esperar o server
local function update(deltaTime: number)
	local localPitch = getCameraPitch()
	if isAlive(localPlayer) then
		AimServiceClient.send(localPitch)
	end

	for player, watched in watchedPlayers do
		if watched.pose then
			local pitch = if player == localPlayer
				then localPitch
				else getPublishedPitch(player.Character)
			watched.pose:update(pitch, deltaTime)
		end
	end
	for character, watched in watchedBots do
		if watched.pose then
			watched.pose:update(getPublishedPitch(character), deltaTime)
		end
	end
end

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(unwatchPlayer)
for _, player in Players:GetPlayers() do
	watchPlayer(player)
end

CollectionService:GetInstanceAddedSignal(BotConfig.CharacterTag):Connect(watchBot)
CollectionService:GetInstanceRemovedSignal(BotConfig.CharacterTag):Connect(unwatchBot)
for _, character in CollectionService:GetTagged(BotConfig.CharacterTag) do
	task.spawn(watchBot, character)
end

RunService.PreSimulation:Connect(update)
