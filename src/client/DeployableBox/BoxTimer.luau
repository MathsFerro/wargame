--!strict
-- Anel no centro de uma caixa que esvazia até ela sumir. Aparece só de perto e, sem AlwaysOnTop,
-- paredes e blocos o escondem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local createRingSegments = require(script.Parent.Parent.Ring.createRingSegments)

local TIMER = DeployableBoxConfig.Timer

type State = {
	_model: Model,
	_billboard: BillboardGui,
	_segments: { Frame },
	_thread: thread?,
}

local BoxTimer = {}
BoxTimer.__index = BoxTimer

export type BoxTimer = typeof(setmetatable({} :: State, BoxTimer))

local function createBillboard(model: Model, parent: Instance): BillboardGui
	local size = TIMER.Diameter + TIMER.Thickness * 2
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "BoxTimer"
	billboard.Size = UDim2.fromOffset(size, size)
	billboard.MaxDistance = TIMER.MaxDistance
	billboard.LightInfluence = 0
	-- No espaço da câmera: vem para a frente sem sair do centro da caixa
	billboard.StudsOffset = Vector3.zAxis * TIMER.CameraOffset
	billboard.Adornee = model:FindFirstChild("Body") :: BasePart?
	billboard.Parent = parent

	return billboard
end

local function createSegments(parent: Instance): { Frame }
	local segments = createRingSegments(parent, TIMER)
	for index, segment in segments do
		segment.BackgroundColor3 = TIMER.Color:Lerp(TIMER.EndColor, (index - 1) / (#segments - 1))
	end

	return segments
end

function BoxTimer.refresh(self: BoxTimer)
	local expiresAt = self._model:GetAttribute(DeployableBoxConfig.ExpiresAtAttribute) :: number?
	local remaining = if expiresAt
		then expiresAt - Workspace:GetServerTimeNow()
		else DeployableBoxConfig.Lifetime
	local fraction = math.clamp(remaining / DeployableBoxConfig.Lifetime, 0, 1)
	local filled = math.ceil(fraction * #self._segments)
	-- Os claros somem primeiro: o que resta continua visível sobre o chão
	for index, segment in self._segments do
		segment.Visible = index > #self._segments - filled
	end
end

function BoxTimer.new(model: Model, parent: Instance): BoxTimer
	local billboard = createBillboard(model, parent)
	local self = setmetatable({
		_model = model,
		_billboard = billboard,
		_segments = createSegments(billboard),
		_thread = nil :: thread?,
	}, BoxTimer)

	self._thread = task.spawn(function()
		while true do
			self:refresh()
			task.wait(TIMER.UpdateInterval)
		end
	end)

	return self
end

function BoxTimer.Destroy(self: BoxTimer)
	if self._thread then
		task.cancel(self._thread)
		self._thread = nil
	end
	self._billboard:Destroy()
end

return BoxTimer
