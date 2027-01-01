--!strict
-- Chamada "STEAL" sobre a bandeira inimiga: o texto em cima de um círculo com a bandeirinha,
-- na cor do time dono, com tamanho fixo na tela e através das paredes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local createFlagGlyph = require(script.Parent.createFlagGlyph)

local MARKER = FlagConfig.Marker
local CALLOUT = FlagConfig.StealCallout

local function createStroke(parent: Instance)
	local stroke = Instance.new("UIStroke")
	stroke.Color = MARKER.StrokeColor
	stroke.Thickness = CALLOUT.StrokeThickness
	stroke.Parent = parent
end

local function createLabel(color: Color3, parent: Instance)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, CALLOUT.TextHeight)
	label.BackgroundTransparency = 1
	label.FontFace = SettingsConfig.Menu.TitleFont
	label.Text = CALLOUT.Text
	label.TextColor3 = color
	label.TextSize = CALLOUT.TextSize
	label.Parent = parent
	createStroke(label)
end

local function createCircle(color: Color3, parent: Instance)
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 1)
	circle.Position = UDim2.fromScale(0.5, 1)
	circle.Size = UDim2.fromOffset(CALLOUT.CircleSize, CALLOUT.CircleSize)
	circle.BackgroundColor3 = color
	circle.BorderSizePixel = 0
	circle.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = circle
	createStroke(circle)

	local glyph = Instance.new("Frame")
	glyph.AnchorPoint = Vector2.one / 2
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	glyph.Size = UDim2.fromOffset(MARKER.BoxSize, MARKER.BoxSize)
	glyph.BackgroundTransparency = 1
	glyph.Parent = circle
	createFlagGlyph(CALLOUT.GlyphColor, CALLOUT.GlyphColor, glyph)

	local scale = Instance.new("UIScale")
	scale.Scale = CALLOUT.GlyphScale
	scale.Parent = glyph
end

local function createStealBillboard(color: Color3, parent: Instance): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "FlagStealCallout"
	billboard.Size = UDim2.fromOffset(CALLOUT.Width, CALLOUT.TextHeight + CALLOUT.CircleSize)
	-- Cresce para cima do ponto, sem cobrir a bandeira de longe
	billboard.SizeOffset = Vector2.new(0, 0.5)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.ResetOnSpawn = false
	billboard.Enabled = false

	createLabel(color, billboard)
	createCircle(color, billboard)
	billboard.Parent = parent

	return billboard
end

return createStealBillboard
