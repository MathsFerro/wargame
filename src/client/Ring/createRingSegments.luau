--!strict
-- Tracinhos em círculo, no sentido horário a partir do topo: um anel de progresso sem imagem.

export type Style = {
	read Diameter: number,
	read Thickness: number,
	read Segments: number,
	read Color: Color3,
	read Gap: number?, -- em pixels; sem ele os tracinhos se emendam
}

local function createRingSegments(parent: Instance, style: Style): { Frame }
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.one / 2
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromOffset(style.Diameter, style.Diameter)
	ring.BackgroundTransparency = 1
	ring.Parent = parent

	local arc = math.pi * style.Diameter / style.Segments
	local gap = style.Gap
	local length = if gap then math.round(arc - gap) else math.ceil(arc) + 1
	local segments = {}
	for index = 1, style.Segments do
		local angle = (index - 0.5) / style.Segments * 2 * math.pi
		local segment = Instance.new("Frame")
		segment.AnchorPoint = Vector2.one / 2
		segment.Position = UDim2.fromScale(0.5 + math.sin(angle) / 2, 0.5 - math.cos(angle) / 2)
		segment.Size = UDim2.fromOffset(length, style.Thickness)
		segment.Rotation = math.deg(angle)
		segment.BackgroundColor3 = style.Color
		segment.BorderSizePixel = 0
		segment.Parent = ring
		table.insert(segments, segment)
	end

	return segments
end

return createRingSegments
