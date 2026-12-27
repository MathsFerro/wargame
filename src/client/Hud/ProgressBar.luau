--!strict
-- Barra de progresso em cápsula, no estilo de docs/refs/ui/Progressbar: contorno escuro, trilho,
-- preenchimento com degradê e um brilho no topo. O tamanho pedido já inclui o contorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProgressBarConfig = require(ReplicatedStorage.Shared.ProgressBarConfig)

export type FillColors = { Top: Color3, Bottom: Color3 }

type State = {
	_fill: Frame,
	_gradient: UIGradient,
}

local ProgressBar = {}
ProgressBar.__index = ProgressBar

export type ProgressBar = typeof(setmetatable({} :: State, ProgressBar))

local function createCapsule(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame

	return frame
end

local function createTrack(parent: Instance, position: UDim2, size: UDim2): Frame
	local outline = ProgressBarConfig.OutlineThickness
	local track = createCapsule(parent, "Track")
	track.Position = position + UDim2.fromOffset(outline, outline)
	track.Size = size - UDim2.fromOffset(outline * 2, outline * 2)
	track.BackgroundColor3 = ProgressBarConfig.TrackColor

	local stroke = Instance.new("UIStroke")
	stroke.Color = ProgressBarConfig.OutlineColor
	stroke.Thickness = outline
	stroke.Parent = track

	return track
end

local function createFill(track: Frame): (Frame, UIGradient)
	local padding = ProgressBarConfig.FillPadding
	local area = Instance.new("Frame")
	area.Name = "FillArea"
	area.Position = UDim2.fromOffset(padding, padding)
	area.Size = UDim2.new(1, -padding * 2, 1, -padding * 2)
	area.BackgroundTransparency = 1
	area.Parent = track

	-- Branco, para o degradê mostrar as cores como são
	local fill = createCapsule(area, "Fill")
	fill.BackgroundColor3 = Color3.new(1, 1, 1)

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Parent = fill

	return fill, gradient
end

local function createShine(fill: Frame)
	local config = ProgressBarConfig.Shine
	local shine = createCapsule(fill, "Shine")
	shine.Position = UDim2.fromOffset(config.SideInset, config.TopInset)
	shine.Size = UDim2.new(1, -config.SideInset * 2, 0, config.Height)
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = config.Transparency
end

function ProgressBar.new(
	parent: Instance,
	position: UDim2,
	size: UDim2,
	colors: FillColors
): ProgressBar
	local fill, gradient = createFill(createTrack(parent, position, size))
	createShine(fill)

	local self = setmetatable({ _fill = fill, _gradient = gradient }, ProgressBar)
	self:setColors(colors)
	self:setFraction(1)

	return self
end

function ProgressBar.setFraction(self: ProgressBar, fraction: number)
	local clamped = math.clamp(fraction, 0, 1)
	self._fill.Visible = clamped > 0
	self._fill.Size = UDim2.fromScale(clamped, 1)
end

function ProgressBar.setColors(self: ProgressBar, colors: FillColors)
	self._gradient.Color = ColorSequence.new(colors.Top, colors.Bottom)
end

return ProgressBar
