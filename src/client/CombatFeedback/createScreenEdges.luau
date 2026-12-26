--!strict
-- Faixas nas quatro bordas da tela, que esmaecem em direção ao centro. A transparência de cada
-- faixa fica a cargo de quem as cria.

type Edge = { anchor: Vector2, isHorizontal: boolean, rotation: number }

-- O gradiente é opaco no início: a rotação põe esse início na borda da tela
local EDGES: { Edge } = {
	{ anchor = Vector2.new(0, 0), isHorizontal = true, rotation = 90 },
	{ anchor = Vector2.new(0, 1), isHorizontal = true, rotation = -90 },
	{ anchor = Vector2.new(0, 0), isHorizontal = false, rotation = 0 },
	{ anchor = Vector2.new(1, 0), isHorizontal = false, rotation = 180 },
}

-- edgeSize é a fração da tela coberta a partir de cada borda. A tela do pai precisa cobrir a
-- janela inteira
local function createScreenEdges(parent: Instance, color: Color3, edgeSize: number): { Frame }
	local frames: { Frame } = {}

	for _, edge in EDGES do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = edge.anchor
		frame.Position = UDim2.fromScale(edge.anchor.X, edge.anchor.Y)
		frame.Size = if edge.isHorizontal
			then UDim2.fromScale(1, edgeSize)
			else UDim2.fromScale(edgeSize, 1)
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Parent = parent

		local gradient = Instance.new("UIGradient")
		gradient.Rotation = edge.rotation
		gradient.Transparency = NumberSequence.new(0, 1)
		gradient.Parent = frame

		table.insert(frames, frame)
	end

	return frames
end

return createScreenEdges
