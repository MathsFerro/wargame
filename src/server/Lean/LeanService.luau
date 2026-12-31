--!strict
-- Regra da inclinação para os lados: quem pode inclinar, quanto cabe, a pose e a velocidade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local CrouchService = require(script.Parent.Parent.Crouch.CrouchService)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LeanConfig = require(ReplicatedStorage.Shared.LeanConfig)
local LeanPoseModule = require(ReplicatedStorage.Shared.Modules.LeanPoseModule)
local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local MotorModule = require(ReplicatedStorage.Shared.Modules.MotorModule)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

export type Response = { Success: boolean, Message: string }
export type LeanStartObserver = (player: Player) -> ()

type Lean = {
	character: Model,
	humanoid: Humanoid,
	side: number, -- -1 ou 1
	rootJoint: Motor6D?,
	nextMeasureTime: number,
	connections: { RBXScriptConnection },
}

-- O último lado adotado, que continua valendo depois de endireitar
type SideChange = { side: number, time: number }

local leans: { [Player]: Lean } = {}
local sideChanges: { [Player]: SideChange } = {}
local leanStartObservers: { LeanStartObserver } = {}
local requestLimiter = RateLimiterModule.new(LeanConfig.RequestBurst, LeanConfig.RequestsPerSecond)

local LeanService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

-- O raio do tiro usa o corpo que o server enxerga. Deitado, a RootJoint mantém a pose deitada
local function poseBody(character: Model, offset: number)
	local prone = if CrouchPoseModule.isProne(character) then 1 else 0
	local rightHip, leftHip = LeanPoseModule.hipC0s(offset)

	MotorModule.setC0(
		character,
		"HumanoidRootPart",
		"RootJoint",
		LeanPoseModule.rootC0(offset, prone)
	)
	MotorModule.setC0(character, "Torso", "Right Hip", rightHip)
	MotorModule.setC0(character, "Torso", "Left Hip", leftHip)
end

local function publish(character: Model, side: number, amount: number)
	character:SetAttribute(LeanConfig.SideAttribute, side)
	character:SetAttribute(LeanConfig.AmountAttribute, amount)
end

-- Para baixo, para o arredondamento nunca pôr o corpo dentro de uma parede
local function findPublishedAmount(character: Model, side: number): number
	local amount = LeanSpaceModule.findAmount(character, side)

	return math.floor(amount / LeanConfig.AmountStep) * LeanConfig.AmountStep
end

-- Só escreve quando o que cabe muda
local function refresh(lean: Lean)
	local character, side = lean.character, lean.side
	lean.nextMeasureTime = os.clock() + 1 / LeanConfig.SpaceMeasureRate
	local amount = findPublishedAmount(character, side)
	if LeanPoseModule.getOffset(character) == side * amount then
		return
	end

	publish(character, side, amount)
	poseBody(character, side * amount)
end

function LeanService.stop(player: Player)
	local lean = leans[player]
	if not lean then
		return
	end

	leans[player] = nil
	for _, connection in lean.connections do
		connection:Disconnect()
	end
	publish(lean.character, 0, 0)
	-- Um corpo morto não precisa endireitar
	if lean.humanoid.Health > 0 then
		poseBody(lean.character, 0)
	end
	WalkSpeedService.release(lean.humanoid, "Lean")
end

local function watchLean(player: Player, humanoid: Humanoid): { RBXScriptConnection }
	local function stop()
		LeanService.stop(player)
	end

	return {
		humanoid.Died:Connect(stop),
		player.CharacterRemoving:Connect(stop),
	}
end

local function startLeaning(player: Player, character: Model, humanoid: Humanoid, side: number)
	local lean: Lean = {
		character = character,
		humanoid = humanoid,
		side = side,
		rootJoint = MotorModule.find(character, "HumanoidRootPart", "RootJoint"),
		nextMeasureTime = 0,
		connections = watchLean(player, humanoid),
	}
	leans[player] = lean
	WalkSpeedService.request(humanoid, "Lean", LeanConfig.WalkSpeed)
	refresh(lean)
	for _, observer in leanStartObservers do
		observer(player)
	end
end

local function isSwitchingTooFast(player: Player, side: number): boolean
	local last = sideChanges[player]

	return last ~= nil
		and last.side ~= side
		and os.clock() - last.time < LeanConfig.SideSwitchInterval
end

-- side já chega como -1, 0 ou 1, validado pelo controller
function LeanService.setLean(player: Player, side: number): Response
	if side == 0 then
		-- Sem rate limit: um pedido de desligar nunca pode ser descartado
		LeanService.stop(player)
		return { Success = true, Message = "Stopped leaning" }
	end

	local character = CharacterModule.findAlive(player)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid then
		return reject("You can't lean right now")
	end

	if CrouchService.isCrouching(player) then
		return reject("Crouching")
	end
	if character:GetAttribute(LadderConfig.CharacterAttribute) then
		return reject("You can't lean on a ladder")
	end

	local lean = leans[player]
	if lean and lean.side == side then
		return { Success = true, Message = "Already leaning" }
	end

	-- A arma só é exigida para começar: trocar de lado vale sem ela
	if not lean and not WeaponService.findUsableWeapon(character) then
		return reject("You need a weapon to lean")
	end

	if isSwitchingTooFast(player, side) then
		return reject("Switching sides too fast")
	end

	if not requestLimiter.allow(player) then
		return reject("Leaning too fast")
	end

	sideChanges[player] = { side = side, time = os.clock() }
	if lean then
		lean.side = side
		refresh(lean)
	else
		startLeaning(player, character, humanoid, side)
	end

	return { Success = true, Message = "Leaning" }
end

function LeanService.observeLeanStart(observer: LeanStartObserver)
	table.insert(leanStartObservers, observer)
end

-- O espaço muda enquanto se anda. A animação replicada da RootJoint tiraria o tronco da pose.
-- Precisa rodar em PreSimulation, depois da animação
local function update()
	local now = os.clock()
	for _, lean in leans do
		if now >= lean.nextMeasureTime then
			refresh(lean)
		end
		if lean.rootJoint then
			lean.rootJoint.Transform = CFrame.identity
		end
	end
end

function LeanService.init()
	RunService.PreSimulation:Connect(update)
	CrouchService.observeCrouchStart(LeanService.stop)
	Players.PlayerRemoving:Connect(function(player)
		LeanService.stop(player)
		requestLimiter.forget(player)
		sideChanges[player] = nil
	end)
end

return table.freeze(LeanService)
