--!strict
-- Um arco em volta da mira, feito de traços retos, apontando para um lado da tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)

local CONFIG = CombatFeedbackConfig.DirectionArc

local SEGMENT_ANGLE = math.rad(CONFIG.Span) / CONFIG.Segments
local SEGMENT_LENGTH = math.ceil(CONFIG.Radius * SEGMENT_ANGLE)

type State = {
	_container: Frame,
	_segments: { Frame },
}

local DirectionArc = {}
DirectionArc.__index = DirectionArc

export type DirectionArc = typeof(setmetatable({} :: State, DirectionArc))

function DirectionArc.new(parent: Instance): DirectionArc
	-- Um ponto no centro da tela, em volta do qual o arco gira
	local container = Instance.new("Frame")
	container.Name = "DirectionArc"
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(0, 0)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	local segments: { Frame } = {}
	for _ = 1, CONFIG.Segments do
		local segment = Instance.new("Frame")
		segment.AnchorPoint = Vector2.new(0.5, 0.5)
		segment.Size = UDim2.fromOffset(SEGMENT_LENGTH, CONFIG.Thickness)
		segment.BackgroundColor3 = CONFIG.Color
		segment.BorderSizePixel = 0
		segment.Parent = container
		table.insert(segments, segment)
	end

	return setmetatable({ _container = container, _segments = segments }, DirectionArc)
end

-- angle em radianos, no sentido horário a partir do alto da tela; opacity vai de 0 a 1
function DirectionArc.point(self: DirectionArc, angle: number, opacity: number)
	local transparency = 1 - (1 - CONFIG.Transparency) * opacity

	for index, segment in self._segments do
		local segmentAngle = angle + (index - (CONFIG.Segments + 1) / 2) * SEGMENT_ANGLE
		segment.Position = UDim2.fromOffset(
			math.sin(segmentAngle) * CONFIG.Radius,
			-math.cos(segmentAngle) * CONFIG.Radius
		)
		segment.Rotation = math.deg(segmentAngle)
		segment.BackgroundTransparency = transparency
	end
end

function DirectionArc.setVisible(self: DirectionArc, isVisible: boolean)
	self._container.Visible = isVisible
end

function DirectionArc.Destroy(self: DirectionArc)
	self._container:Destroy()
end

return DirectionArc
