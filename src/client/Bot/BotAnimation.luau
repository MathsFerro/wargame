--!strict
-- Animação de um bot vivo: parado, andando, pulando ou caindo, conforme a velocidade do corpo. Os
-- braços com arma continuam com a pose do AimPose, que é escrita depois da animação.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)

local settings = BotNavigationConfig.Animation

local WAIT_TIMEOUT = 10

type Motion = "Idle" | "Walk" | "Jump" | "Fall"

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_root: BasePart,
	_tracks: { [Motion]: AnimationTrack },
	_current: Motion?,
	_isAirborne: boolean,
}

local BotAnimation = {}
BotAnimation.__index = BotAnimation

export type BotAnimation = typeof(setmetatable({} :: State, BotAnimation))

local function loadTrack(animator: Animator, id: string, isLooped: boolean): AnimationTrack
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = isLooped

	return track
end

-- Espera o corpo replicar. nil se ele for retirado antes
function BotAnimation.new(character: Model): BotAnimation?
	local humanoid = character:WaitForChild("Humanoid", WAIT_TIMEOUT)
	local root = character:WaitForChild("HumanoidRootPart", WAIT_TIMEOUT)
	local animator = if humanoid then humanoid:WaitForChild("Animator", WAIT_TIMEOUT) else nil
	if not humanoid or not root or not animator or not character:IsDescendantOf(workspace) then
		return nil
	end

	return setmetatable({
		_character = character,
		_humanoid = humanoid :: Humanoid,
		_root = root :: BasePart,
		_tracks = {
			Idle = loadTrack(animator :: Animator, settings.IdleId, true),
			Walk = loadTrack(animator :: Animator, settings.WalkId, true),
			Jump = loadTrack(animator :: Animator, settings.JumpId, false),
			Fall = loadTrack(animator :: Animator, settings.FallId, true),
		} :: { [Motion]: AnimationTrack },
		_current = nil :: Motion?,
		_isAirborne = false,
	}, BotAnimation)
end

local function play(self: BotAnimation, motion: Motion?)
	if self._current == motion then
		return
	end

	if self._current then
		self._tracks[self._current]:Stop(settings.FadeTime)
	end
	self._current = motion
	if motion then
		self._tracks[motion]:Play(settings.FadeTime)
	end
end

-- No alto do pulo a velocidade vertical é quase zero: quem já estava no ar só sai dele com apoio
local function updateAirborne(self: BotAnimation, verticalSpeed: number)
	if self._isAirborne or math.abs(verticalSpeed) > settings.MinAirSpeed then
		self._isAirborne = not BlockSpaceModule.isStanding(self._character, self._root)
	end
end

function BotAnimation.update(self: BotAnimation)
	if self._humanoid.Health <= 0 then
		play(self, nil)
		return
	end

	local velocity = self._root.AssemblyLinearVelocity
	updateAirborne(self, velocity.Y)
	if self._isAirborne then
		play(self, if velocity.Y > 0 then "Jump" else "Fall")
		return
	end

	local speed = Vector2.new(velocity.X, velocity.Z).Magnitude
	if speed < settings.MinMovingSpeed then
		play(self, "Idle")
		return
	end

	play(self, "Walk")
	self._tracks.Walk:AdjustSpeed(speed / settings.WalkSpeed)
end

function BotAnimation.Destroy(self: BotAnimation)
	for _, track in self._tracks do
		track:Stop(0)
		track:Destroy()
	end
end

return BotAnimation
