--!strict
-- A subida do próprio personagem: andar contra a escada sobe, afastar-se dela desce, e no topo ele
-- passa para cima da estrutura. Quem está na escada, para o jogo, o server decide pela posição.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LadderReachModule = require(ReplicatedStorage.Shared.Modules.LadderReachModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

type Contact = LadderReachModule.Contact

-- A passagem para cima da estrutura, no fim da subida
type Mount = {
	frame: CFrame,
	endTime: number,
}

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_root: BasePart,
	_attachment: Attachment,
	_mover: LinearVelocity,
	_track: AnimationTrack?,
	_mount: Mount?,
	_blockedUntil: number, -- quando pode agarrar de novo
}

local CLIMB = LadderConfig.Climb

local LadderClimb = {}
LadderClimb.__index = LadderClimb

export type LadderClimb = typeof(setmetatable({} :: State, LadderClimb))

local function loadTrack(humanoid: Humanoid): AnimationTrack?
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = LadderConfig.Animation.Id
	local track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = true

	return track
end

-- Desligado, ele não age sobre a física. Ligado, manda na velocidade inteira e vence a gravidade
local function createMover(root: BasePart): (LinearVelocity, Attachment)
	local attachment = Instance.new("Attachment")
	attachment.Name = "LadderAttachment"
	attachment.Parent = root

	local mover = Instance.new("LinearVelocity")
	mover.Name = "LadderVelocity"
	mover.Attachment0 = attachment
	mover.RelativeTo = Enum.ActuatorRelativeTo.World
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	mover.ForceLimitsEnabled = true
	mover.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	mover.MaxForce = CLIMB.MaxForce
	mover.Enabled = false
	mover.Parent = root

	return mover, attachment
end

function LadderClimb.new(character: Model, humanoid: Humanoid, root: BasePart): LadderClimb
	-- As duas subidas disputariam o personagem
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	local mover, attachment = createMover(root)

	return setmetatable({
		_character = character,
		_humanoid = humanoid,
		_root = root,
		_attachment = attachment,
		_mover = mover,
		_track = loadTrack(humanoid),
		_mount = nil,
		_blockedUntil = 0,
	}, LadderClimb)
end

local function grab(self: LadderClimb)
	self._mover.VectorVelocity = Vector3.zero
	self._mover.Enabled = true
	if self._track then
		self._track:Play(LadderConfig.Animation.FadeTime)
	end
end

local function release(self: LadderClimb)
	self._mover.Enabled = false
	self._mount = nil
	if self._track then
		self._track:Stop(LadderConfig.Animation.FadeTime)
	end
end

local function move(self: LadderClimb, velocity: Vector3)
	self._mover.VectorVelocity = velocity
	if self._track then
		self._track:AdjustSpeed(velocity.Y / CLIMB.Speed * LadderConfig.Animation.Speed)
	end
end

-- Quanto o jogador anda contra a escada, de -1 a 1
local function getPush(self: LadderClimb, frame: CFrame): number
	return self._humanoid.MoveDirection:Dot(frame.LookVector)
end

-- Pela frente, andando contra ela, ou pelo topo, andando para trás com ela logo abaixo
local function canGrab(self: LadderClimb, contact: Contact): boolean
	local push = getPush(self, contact.frame)
	if contact.rise < -CLIMB.TopRange then
		return push >= CLIMB.MinPush and contact.depth <= CLIMB.GrabDepth
	end

	return push <= -CLIMB.MinPush
		and self._root.CFrame.LookVector:Dot(contact.frame.LookVector) >= CLIMB.TopMinFacing
end

local function tryGrab(self: LadderClimb)
	local isBlocked = os.clock() < self._blockedUntil
		or self._humanoid.MoveDirection.Magnitude < CLIMB.MinPush
		or self._character:GetAttribute(CrouchConfig.CrouchingAttribute) == true
	if isBlocked then
		return
	end

	local contact = LadderReachModule.find(self._character, self._root)
	if contact and canGrab(self, contact) then
		grab(self)
	end
end

-- Se cabe em pé sobre a estrutura: a escada pode acabar no meio de uma parede
local function canMount(self: LadderClimb, contact: Contact): boolean
	local start = CFrame.lookAlong(
		self._root.Position + Vector3.yAxis * CLIMB.MountBodyOffset,
		contact.frame.LookVector
	)
	local distance = contact.depth + CLIMB.MountPast
	local hit = SceneryModule.castBox(start, CLIMB.MountBody, contact.frame.LookVector * distance)

	return hit == nil
end

local function continueMount(self: LadderClimb, mount: Mount)
	local depth = mount.frame:PointToObjectSpace(self._root.Position).Z
	if depth <= -CLIMB.MountPast then
		release(self)
		return
	end
	if os.clock() >= mount.endTime then
		release(self)
		self._blockedUntil = os.clock() + CLIMB.RegrabDelay
		return
	end

	move(self, mount.frame.LookVector * CLIMB.MountSpeed)
end

local function getVerticalSpeed(self: LadderClimb, contact: Contact): number
	local push = getPush(self, contact.frame)
	-- Entrando pelo topo, só desce depois de os pés passarem da borda
	local isOverEdge = contact.rise > -CLIMB.TopRange and contact.depth < CLIMB.EdgeDepth
	if math.abs(push) < CLIMB.MinPush or (push < 0 and isOverEdge) then
		return 0
	end

	return push * CLIMB.Speed
end

-- Andando mais de lado que contra a escada. Subir na diagonal não pode tirar pela ponta dela
local function getSideVelocity(self: LadderClimb, frame: CFrame): Vector3
	local along = self._humanoid.MoveDirection:Dot(frame.RightVector)
	if math.abs(along) <= math.abs(getPush(self, frame)) then
		return Vector3.zero
	end

	return frame.RightVector * along * CLIMB.Speed
end

local function climb(self: LadderClimb)
	local contact = LadderReachModule.find(self._character, self._root)
	if not contact then
		release(self)
		return
	end

	local vertical = getVerticalSpeed(self, contact)
	local isAtFoot = contact.rise < -CLIMB.TopRange
		and vertical <= 0
		and BlockSpaceModule.isStanding(self._character, self._root, contact.frame.LookVector)
	if isAtFoot then
		release(self)
		return
	end

	if vertical > 0 and contact.rise >= CLIMB.MountRise then
		vertical = 0
		if canMount(self, contact) then
			self._mount = { frame = contact.frame, endTime = os.clock() + CLIMB.MountTimeout }
		end
	end

	local pull = (CLIMB.BodyDepth - contact.depth) * CLIMB.DepthGain
	local outward = -contact.frame.LookVector * math.clamp(pull, -CLIMB.Speed, CLIMB.Speed)
	move(self, outward + getSideVelocity(self, contact.frame) + Vector3.yAxis * vertical)
end

-- Chamado a cada passo da física
function LadderClimb.step(self: LadderClimb)
	if not self._mover.Enabled then
		tryGrab(self)
		return
	end

	if self._mount then
		continueMount(self, self._mount)
		return
	end

	climb(self)
end

-- Solta para longe da escada e não agarra logo em seguida, mesmo ainda andando contra ela
function LadderClimb.jump(self: LadderClimb)
	if not self._mover.Enabled then
		return
	end

	local contact = LadderReachModule.find(self._character, self._root)
	release(self)
	self._blockedUntil = os.clock() + CLIMB.RegrabDelay
	if contact then
		self._root.AssemblyLinearVelocity = -contact.frame.LookVector * CLIMB.JumpAway
			+ Vector3.yAxis * CLIMB.JumpUp
	end
end

function LadderClimb.Destroy(self: LadderClimb)
	release(self)
	if self._track then
		self._track:Destroy()
	end
	self._mover:Destroy()
	self._attachment:Destroy()
end

return LadderClimb
