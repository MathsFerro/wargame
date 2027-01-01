--!strict
-- O brilho suave atrás dos hexágonos: círculos sobrepostos, mais fortes no centro da região.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapBarrierConfig = require(ReplicatedStorage.Shared.MapBarrierConfig)

local GLOW = MapBarrierConfig.Glow
local DIAMETER = MapBarrierConfig.Radius * 2
local THICKNESS = 0.05

export type BarrierGlow = {
	update: (self: BarrierGlow, center: Vector2, strength: number) -> (),
}

local BarrierGlow = {}
BarrierGlow.__index = BarrierGlow

local function createPart(parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = "Glow"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(DIAMETER, DIAMETER, THICKNESS)
	part.Parent = parent

	return part
end

local function createLayers(part: Part): { Frame }
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = GLOW.PixelsPerStud
	surface.LightInfluence = 0
	surface.Active = false
	surface.Parent = part

	local layers: { Frame } = {}
	for index = 1, GLOW.Layers do
		local layer = Instance.new("Frame")
		layer.AnchorPoint = Vector2.one / 2
		layer.Position = UDim2.fromScale(0.5, 0.5)
		layer.Size = UDim2.fromScale(index / GLOW.Layers, index / GLOW.Layers)
		layer.BackgroundColor3 = MapBarrierConfig.Color
		layer.BackgroundTransparency = 1
		layer.BorderSizePixel = 0

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = layer

		layer.Parent = surface
		table.insert(layers, layer)
	end

	return layers
end

-- wall tem a origem no meio da barreira e olha para dentro do mapa
function BarrierGlow.new(wall: CFrame, parent: Instance): BarrierGlow
	local part = createPart(parent)
	local self = setmetatable({
		_wall = wall,
		_part = part,
		_layers = createLayers(part),
	}, BarrierGlow)

	return (self :: any) :: BarrierGlow
end

function BarrierGlow.update(self: any, center: Vector2, strength: number)
	self._part.CFrame = self._wall * CFrame.new(center.X, center.Y, 0)
	for _, layer in self._layers :: { Frame } do
		layer.BackgroundTransparency = 1 - GLOW.LayerOpacity * strength
	end
end

return table.freeze({ new = BarrierGlow.new })
