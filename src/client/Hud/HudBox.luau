--!strict
-- Blocos do HUD no topo da tela, com texto centralizado e legenda embaixo: o padrão do placar e
-- do widget de XP.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = UiConfig.HudBox
local menu = SettingsConfig.Menu

local HudBox = {}

function HudBox.createBox(parent: Instance, x: number, width: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromOffset(x, 0)
	frame.Size = UDim2.fromOffset(width, config.Height)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = config.Transparency
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

-- Ocupa o pai inteiro
function HudBox.createText(parent: Instance, textSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = config.TextStrokeTransparency
	label.Parent = parent

	return label
end

-- Centralizada sob os blocos
function HudBox.createCaption(parent: Instance, width: number): TextLabel
	local caption = HudBox.createText(parent, config.CaptionTextSize)
	caption.AnchorPoint = Vector2.new(0.5, 0)
	caption.Position = UDim2.new(0.5, 0, 0, config.Height)
	caption.Size = UDim2.fromOffset(width, config.CaptionHeight)

	return caption
end

return table.freeze(HudBox)
