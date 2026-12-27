--!strict
-- Regra do agachar (deitar e rastejar): quem pode deitar e levantar, a altura e a pose do corpo
-- e a velocidade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local CrouchSpaceModule = require(ReplicatedStorage.Shared.Modules.CrouchSpaceModule)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)

export type Response = { Success: boolean, Message: string }
export type CrouchStartObserver = (player: Player) -> ()

type Crouch = {
	character: Model,
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
}

local crouches: { [Player]: Crouch } = {}
local lastStartTimes: { [Player]: number } = {}
local lastStandTimes: { [Player]: number } = {}
local crouchStartObservers: { CrouchStartObserver } = {}

local CrouchService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function findMotor(character: Model, partName: string, jointName: string): Motor6D?
	local part = character:FindFirstChild(partName)
	local motor = if part then part:FindFirstChild(jointName) else nil

	return if motor and motor:IsA("Motor6D") then motor else nil
end

local function setC0(character: Model, partName: string, jointName: string, c0: CFrame)
	local motor = findMotor(character, partName, jointName)
	if motor then
		motor.C0 = c0
	end
end

-- amount é 0 em pé e 1 deitado. O raio do tiro usa o corpo que o server enxerga
local function poseBody(character: Model, amount: number)
	local standing = CrouchPoseModule.Standing
	local tilt = CrouchPoseModule.tiltC0
	local armLift = CrouchConfig.EmptyArmLift * amount

	setC0(character, "HumanoidRootPart", "RootJoint", CrouchPoseModule.rootC0(amount))
	setC0(character, "Torso", "Neck", tilt(standing.Neck, CrouchConfig.HeadLift * amount))
	setC0(character, "Torso", "Right Shoulder", tilt(standing.RightShoulder, armLift))
	setC0(character, "Torso", "Left Shoulder", tilt(standing.LeftShoulder, armLift))
end

local ANIMATED_JOINTS = {
	{ "HumanoidRootPart", "RootJoint" },
	{ "Torso", "Right Hip" },
	{ "Torso", "Left Hip" },
	{ "Torso", "Right Shoulder" },
	{ "Torso", "Left Shoulder" },
}

-- A animação de andar replicada mexeria os membros para dentro do chão, onde o tiro não os vê.
-- Precisa rodar em PreSimulation, depois da animação
local function flattenLimbs()
	for _, crouch in crouches do
		for _, joint in ANIMATED_JOINTS do
			local motor = findMotor(crouch.character, joint[1], joint[2])
			if motor then
				motor.Transform = CFrame.identity
			end
		end
	end
end

local function stopCrouching(player: Player)
	local crouch = crouches[player]
	if not crouch then
		return
	end

	crouches[player] = nil
	for _, connection in crouch.connections do
		connection:Disconnect()
	end
	-- Um corpo morto não precisa levantar
	if crouch.humanoid.Health > 0 then
		crouch.humanoid.HipHeight = CrouchConfig.StandingHipHeight
		poseBody(crouch.character, 0)
	end
	crouch.character:SetAttribute(CrouchConfig.CrouchingAttribute, false)
	WalkSpeedService.release(crouch.humanoid, "Crouch")
end

local function watchCrouch(player: Player, humanoid: Humanoid): { RBXScriptConnection }
	local function stop()
		stopCrouching(player)
	end

	return {
		humanoid.Died:Connect(stop),
		player.CharacterRemoving:Connect(stop),
	}
end

local function startCrouching(player: Player, character: Model, humanoid: Humanoid): Response
	if crouches[player] then
		return { Success = true, Message = "Already crouching" }
	end

	local now = os.clock()
	local lastStartTime = lastStartTimes[player]
	if lastStartTime and now - lastStartTime < CrouchConfig.MinStartInterval then
		return reject("Crouching too fast")
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or not BlockSpaceModule.isStanding(character, root) then
		return reject("You can't crouch in the air")
	end

	lastStartTimes[player] = now
	crouches[player] = {
		character = character,
		humanoid = humanoid,
		connections = watchCrouch(player, humanoid),
	}
	humanoid.HipHeight = CrouchConfig.StandingHipHeight - CrouchConfig.Drop
	poseBody(character, 1)
	character:SetAttribute(CrouchConfig.CrouchingAttribute, true)
	WalkSpeedService.request(humanoid, "Crouch", CrouchConfig.WalkSpeed)
	for _, observer in crouchStartObservers do
		observer(player)
	end

	return { Success = true, Message = "Crouching" }
end

-- isCrouching já chega como booleano, validado pelo controller
function CrouchService.setCrouching(player: Player, isCrouching: boolean): Response
	if not CrouchConfig.IsEnabled then
		return reject("Crouching is disabled")
	end

	local character = CharacterModule.findAlive(player)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid then
		return reject("You can't crouch right now")
	end

	if isCrouching then
		return startCrouching(player, character, humanoid)
	end

	if not crouches[player] then
		return { Success = true, Message = "Already standing" }
	end

	local now = os.clock()
	local lastStandTime = lastStandTimes[player]
	if lastStandTime and now - lastStandTime < CrouchConfig.MinStandInterval then
		return reject("Standing too fast")
	end
	lastStandTimes[player] = now

	if not CrouchSpaceModule.canStand(character) then
		return reject("Not enough room to stand")
	end

	stopCrouching(player)

	return { Success = true, Message = "Standing" }
end

function CrouchService.isCrouching(player: Player): boolean
	return crouches[player] ~= nil
end

function CrouchService.observeCrouchStart(observer: CrouchStartObserver)
	table.insert(crouchStartObservers, observer)
end

function CrouchService.init()
	RunService.PreSimulation:Connect(flattenLimbs)
	Players.PlayerRemoving:Connect(function(player)
		stopCrouching(player)
		lastStartTimes[player] = nil
		lastStandTimes[player] = nil
	end)
end

return table.freeze(CrouchService)
