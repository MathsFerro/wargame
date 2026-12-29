--!strict
-- Bandeirinha desenhada por código, em um espaço de MARKER.BoxSize de lado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)

local MARKER = FlagConfig.Marker

local function createShape(size: Vector2, position: Vector2, color: Color3, parent: Instance)
	local shape = Instance.new("Frame")
	shape.Size = UDim2.fromOffset(size.X, size.Y)
	shape.Position = UDim2.fromOffset(position.X, position.Y)
	shape.BackgroundColor3 = color
	shape.BorderSizePixel = 0
	shape.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = MARKER.StrokeColor
	stroke.Thickness = MARKER.StrokeThickness
	stroke.Parent = shape
end

local function createFlagGlyph(poleColor: Color3, clothColor: Color3, parent: Instance)
	local left = (MARKER.BoxSize - MARKER.PoleWidth - MARKER.ClothSize.X) / 2
	createShape(
		Vector2.new(MARKER.PoleWidth, MARKER.BoxSize),
		Vector2.new(left, 0),
		poleColor,
		parent
	)
	createShape(MARKER.ClothSize, Vector2.new(left + MARKER.PoleWidth, 0), clothColor, parent)
end

return createFlagGlyph
