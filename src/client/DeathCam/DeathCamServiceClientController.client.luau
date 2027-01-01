--!strict
-- Entrada da câmera de morte no client: começa na morte e termina no novo personagem.
-- Também vira a câmera em todo nascimento: para a direção do spawn ou, no Self-revive, para onde o
-- jogador olhava antes de morrer.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DeathCam = require(script.Parent.DeathCam)
local DeathCamServiceClient = require(script.Parent.DeathCamServiceClient)
local DeathCamState = require(script.Parent.DeathCamState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local player = Players.LocalPlayer

local deathCam: DeathCam.DeathCam? = nil
-- O aviso do server pode chegar antes de a morte ser percebida aqui
local pendingEliminator: ParticipantModule.Participant? = nil
local diedConnection: RBXScriptConnection? = nil
-- Para onde o jogador olhava na última morte
local deathDirection: Vector3? = nil

local function startDeathCam()
	local camera = workspace.CurrentCamera
	if deathCam or not camera then
		return
	end

	deathDirection = camera.CFrame.LookVector
	local newDeathCam = DeathCam.new(camera)
	deathCam = newDeathCam

	if pendingEliminator then
		newDeathCam:follow(pendingEliminator)
		pendingEliminator = nil
	end
end

local function endDeathCam()
	pendingEliminator = nil

	if deathCam then
		deathCam:Destroy()
		deathCam = nil
	end
end

-- Pelo time, e não pela rotação do corpo: ela pode não ter chegado do server, ou a 1ª pessoa já a
-- ter trocado pela da câmera
local function findSpawnDirection(rootPart: BasePart): Vector3
	if deathDirection and player:GetAttribute(ReviveConfig.RevivedAttribute) then
		return deathDirection
	end

	local team = player.Team
	for _, settings in TeamConfig.Teams do
		if team and team.Name == settings.Name then
			return settings.SpawnDirection
		end
	end

	return rootPart.CFrame.LookVector
end

-- A 1ª pessoa parte da rotação atual da câmera, que no nascimento é a padrão ou a deixada pela
-- câmera de morte, e não a do spawn nem a de antes da morte
local function faceSpawnDirection(camera: Camera, rootPart: BasePart)
	camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, findSpawnDirection(rootPart))
end

local function onCharacterAdded(character: Model)
	if diedConnection then
		diedConnection:Disconnect()
		diedConnection = nil
	end
	endDeathCam()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	if player.Character ~= character then
		return
	end

	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraSubject = humanoid
		faceSpawnDirection(camera, rootPart)
		-- De novo no quadro seguinte, caso a câmera padrão ainda estivesse se ajustando
		RunService.PreRender:Wait()
		if player.Character ~= character then
			return
		end
		faceSpawnDirection(camera, rootPart)
	end

	diedConnection = humanoid.Died:Connect(startDeathCam)
	if humanoid.Health <= 0 then
		startDeathCam()
	end
end

DeathCamServiceClient.onEliminated(function(eliminator)
	if deathCam then
		deathCam:follow(eliminator)
		return
	end

	pendingEliminator = eliminator
end)

DeathCamState.onStopRequested(function()
	if deathCam then
		deathCam:stopFollowing()
	end
end)

-- Na queda do mapa só este aviso chega
LocalDeath.observe(startDeathCam)
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
	onCharacterAdded(player.Character)
end
