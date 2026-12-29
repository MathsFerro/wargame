--!strict
-- Entrada da câmera de morte no client: começa na morte e termina no novo personagem.
-- Também vira a câmera para a direção do spawn em todo nascimento, inclusive o primeiro.

local Players = game:GetService("Players")

local DeathCam = require(script.Parent.DeathCam)
local DeathCamServiceClient = require(script.Parent.DeathCamServiceClient)
local DeathCamState = require(script.Parent.DeathCamState)

local player = Players.LocalPlayer

local deathCam: DeathCam.DeathCam? = nil
-- O aviso do server pode chegar antes de a morte ser percebida aqui
local pendingEliminator: Player? = nil
local diedConnection: RBXScriptConnection? = nil

local function startDeathCam()
	local camera = workspace.CurrentCamera
	if deathCam or not camera then
		return
	end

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

-- A 1ª pessoa parte da rotação atual da câmera, que no nascimento é a padrão ou a deixada pela
-- câmera de morte, e não a do spawn
local function faceCharacterDirection(camera: Camera, rootPart: BasePart)
	camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, rootPart.CFrame.LookVector)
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
		faceCharacterDirection(camera, rootPart)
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

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
	onCharacterAdded(player.Character)
end
