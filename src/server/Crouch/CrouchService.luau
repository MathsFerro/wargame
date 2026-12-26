--!strict
-- Regra do agachar: quem pode agachar e levantar, a altura e a pose do corpo e a velocidade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

-- amount é 0 em pé e 1 agachado. O raio do tiro usa as pernas que o server enxerga
local function poseLegs(character: Model, amount: number)
	local torso = character:FindFirstChild("Torso")
	if not torso then
		return
	end

	for _, hip in CrouchPoseModule.Hips do
		local motor = torso:FindFirstChild(hip.jointName)
		if motor and motor:IsA("Motor6D") then
			motor.C0 = CrouchPoseModule.hipC0(hip, amount)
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
		poseLegs(crouch.character, 0)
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
	poseLegs(character, 1)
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
	Players.PlayerRemoving:Connect(function(player)
		stopCrouching(player)
		lastStartTimes[player] = nil
		lastStandTimes[player] = nil
	end)
end

return table.freeze(CrouchService)
