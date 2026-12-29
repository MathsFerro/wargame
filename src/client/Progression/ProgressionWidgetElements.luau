--!strict
-- Peças visuais do widget de XP: texto, barra, losango do nível e brilho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local config = ProgressionConfig.Widget
local font = SettingsConfig.Menu.TitleFont

local ProgressionWidgetElements = {}

local function createFrame(color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

local function addOutline(color: Color3, parent: GuiObject)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = config.OutlineThickness
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
end

-- Encolhe o texto em vez de cortar os números grandes
local function createText(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = font
	label.TextColor3 = config.TextColor
	label.TextScaled = true
	label.TextStrokeColor3 = config.OutlineColor
	label.TextStrokeTransparency = 0
	label.Parent = parent

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = config.MaxTextSize
	limit.Parent = label

	return label
end

function ProgressionWidgetElements.createXpText(parent: Instance): TextLabel
	local label = createText(parent)
	label.Size = UDim2.new(0, config.TextWidth, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Right

	return label
end

-- A barra termina sob o centro do losango. Devolve o preenchimento e a prévia do ganho
function ProgressionWidgetElements.createBar(parent: Instance): (Frame, Frame)
	local left = config.TextWidth + config.Spacing
	local track = createFrame(config.TrackColor, parent)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, left, 0.5, 0)
	track.Size = UDim2.fromOffset(config.Width - left - config.Height / 2, config.BarHeight)
	addOutline(config.OutlineColor, track)

	-- A prévia é criada antes, para o preenchimento ficar por cima
	local preview = createFrame(config.FillColor, track)
	preview.BackgroundTransparency = config.Bar.PreviewTransparency
	preview.Size = UDim2.fromScale(0, 1)

	local fill = createFrame(config.FillColor, track)
	fill.Size = UDim2.fromScale(0, 1)

	return fill, preview
end

-- Um quadrado girado em 45 graus, com a diagonal na altura do widget. O número fica fora dele,
-- para não girar junto
function ProgressionWidgetElements.createLevelDiamond(parent: Instance): TextLabel
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(1, 0)
	holder.Position = UDim2.fromScale(1, 0)
	holder.Size = UDim2.fromOffset(config.Height, config.Height)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local side = math.floor(config.Height / math.sqrt(2))
	local diamond = createFrame(config.DiamondColor, holder)
	diamond.AnchorPoint = Vector2.new(0.5, 0.5)
	diamond.Position = UDim2.fromScale(0.5, 0.5)
	diamond.Size = UDim2.fromOffset(side, side)
	diamond.Rotation = 45
	addOutline(config.DiamondBorderColor, diamond)

	local label = createText(holder)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromOffset(side, side)

	return label
end

-- Criado antes do resto, para ficar atrás. As camadas começam invisíveis
function ProgressionWidgetElements.createGlow(parent: Instance): { Frame }
	local layers: { Frame } = {}
	for index = 1, config.Glow.Layers do
		local growth = index * config.Glow.LayerSize
		local layer = createFrame(config.Glow.Color, parent)
		layer.Position = UDim2.fromOffset(-growth, -growth)
		layer.Size = UDim2.new(1, growth * 2, 1, growth * 2)
		layer.BackgroundTransparency = 1

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, growth * 2)
		corner.Parent = layer

		table.insert(layers, layer)
	end

	return layers
end

return table.freeze(ProgressionWidgetElements)
