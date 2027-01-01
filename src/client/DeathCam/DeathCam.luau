--!strict
-- Câmera parada no local da morte, que só gira para acompanhar e destacar o eliminador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DeathCamConfig = require(ReplicatedStorage.Shared.DeathCamConfig)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local RENDER_STEP_NAME = "DeathCam"

type State = {
	_camera: Camera,
	_position: Vector3,
	_angles: SpringModule.Spring<Vector2>, -- inclinação e giro, em radianos
	_target: Model?,
	_highlightFolder: Folder,
	_isStopped: boolean,
}

local DeathCam = {}
DeathCam.__index = DeathCam

export type DeathCam = typeof(setmetatable({} :: State, DeathCam))

local function createHighlight(target: Model, parent: Instance)
	local settings = DeathCamConfig.Highlight
	local highlight = Instance.new("Highlight")
	highlight.Name = "EliminatorHighlight"
	highlight.FillColor = settings.FillColor
	highlight.OutlineColor = settings.OutlineColor
	highlight.FillTransparency = settings.FillTransparency
	highlight.OutlineTransparency = settings.OutlineTransparency
	highlight.DepthMode = settings.DepthMode
	highlight.Adornee = target
	highlight.Parent = parent
end

local function turnToTarget(self: DeathCam, deltaTime: number)
	local target = self._target
	local head = if target and target:IsDescendantOf(workspace)
		then target:FindFirstChild("Head")
		else nil

	if head and head:IsA("BasePart") then
		local pitch, yaw = CFrame.lookAt(self._position, head.Position):ToOrientation()
		local currentYaw = self._angles:GetPosition().Y
		-- Pelo caminho mais curto, sem dar a volta ao cruzar os 180 graus
		local difference = math.atan2(math.sin(yaw - currentYaw), math.cos(yaw - currentYaw))
		self._angles:SetTarget(Vector2.new(pitch, currentYaw + difference))
	end

	self._angles:Step(deltaTime)

	local angles = self._angles:GetPosition()
	self._camera.CFrame = CFrame.new(self._position) * CFrame.fromOrientation(angles.X, angles.Y, 0)
end

function DeathCam.new(camera: Camera): DeathCam
	camera.CameraType = Enum.CameraType.Scriptable

	-- Se o eliminador sumir, o Highlight fica sem Adornee e destacaria o pai: nunca o workspace
	local highlightFolder = Instance.new("Folder")
	highlightFolder.Name = "DeathCamHighlight"
	highlightFolder.Parent = workspace

	local pitch, yaw = camera.CFrame:ToOrientation()
	local settings = DeathCamConfig.TurnSpring
	local self = setmetatable({
		_camera = camera,
		_position = camera.CFrame.Position,
		_angles = SpringModule.new(Vector2.new(pitch, yaw), {
			Frequency = settings.Frequency,
			DampingRatio = settings.DampingRatio,
			Manual = true,
		}),
		_target = nil :: Model?,
		_highlightFolder = highlightFolder,
		_isStopped = false,
	}, DeathCam)

	RunService:BindToRenderStep(
		RENDER_STEP_NAME,
		Enum.RenderPriority.Camera.Value + 1,
		function(deltaTime)
			turnToTarget(self, deltaTime)
		end
	)

	return self
end

-- Guarda o corpo atual: se o eliminador morrer, a câmera continua nele.
-- Quem sai antes de o aviso chegar vem como nil
function DeathCam.follow(self: DeathCam, eliminator: ParticipantModule.Participant?)
	local character = if eliminator then ParticipantModule.getCharacter(eliminator) else nil
	if not character or self._target or self._isStopped then
		return
	end

	self._target = character
	createHighlight(character, self._highlightFolder)
end

-- Definitivo nesta morte: um aviso atrasado do server não volta a mover a câmera
function DeathCam.stopFollowing(self: DeathCam)
	self._isStopped = true
	self._target = nil
	self._highlightFolder:ClearAllChildren()

	-- Sem isso, a mola ainda giraria até o último alvo
	local angles = self._angles:GetPosition()
	self._angles:SetTarget(angles)
	self._angles:SetPosition(angles)
end

function DeathCam.Destroy(self: DeathCam)
	RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
	self._angles:Destroy()

	self._highlightFolder:Destroy()
	self._camera.CameraType = Enum.CameraType.Custom
end

return DeathCam
