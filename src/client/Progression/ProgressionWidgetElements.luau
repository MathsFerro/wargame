--!strict
-- Peças visuais do widget de XP: blocos da barra, com o texto, e do nível, e o brilho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudBox = require(script.Parent.Parent.Hud.HudBox)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = ProgressionConfig.Widget
local box = UiConfig.HudBox
local accentColor = SettingsConfig.Menu.AccentColor

local BAR_BOX_WIDTH = config.Width - box.Width - box.Gap

local ProgressionWidgetElements = {}

local function createFrame(color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

-- Devolve o preenchimento, a prévia do ganho e o texto da XP
function ProgressionWidgetElements.createBar(parent: Instance): (Frame, Frame, TextLabel)
	local barBox = HudBox.createBox(parent, 0, BAR_BOX_WIDTH, box.Color)
	local track = createFrame(UiConfig.CardColor, barBox)
	track.AnchorPoint = Vector2.new(0.5, 0.5)
	track.Position = UDim2.fromScale(0.5, 0.5)
	track.Size = UDim2.fromOffset(BAR_BOX_WIDTH - config.BarPadding * 2, config.BarHeight)

	-- A prévia é criada antes, para o preenchimento ficar por cima
	local preview = createFrame(accentColor, track)
	preview.BackgroundTransparency = config.Bar.PreviewTransparency
	preview.Size = UDim2.fromScale(0, 1)

	local fill = createFrame(accentColor, track)
	fill.Size = UDim2.fromScale(0, 1)

	-- Criado depois da barra, para ficar por cima dela
	local xpText = HudBox.createText(barBox, config.TextSize)
	xpText.TextStrokeTransparency = config.TextStrokeTransparency

	return fill, preview, xpText
end

function ProgressionWidgetElements.createLevelBox(parent: Instance): TextLabel
	local color = accentColor:Lerp(Color3.new(), box.Shade)
	local levelBox = HudBox.createBox(parent, BAR_BOX_WIDTH + box.Gap, box.Width, color)

	return HudBox.createText(levelBox, box.NumberTextSize)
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
