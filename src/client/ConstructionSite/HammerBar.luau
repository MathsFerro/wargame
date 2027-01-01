--!strict
-- O que as barras da obra e do reparo têm em comum: o fundo escuro com o martelo, de tamanho fixo na
-- tela. Sem AlwaysOnTop, paredes, blocos e fumaça a escondem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)

local BAR = ConstructionSiteConfig.ProgressBar

export type HammerBar = {
	billboard: BillboardGui,
	track: Frame, -- à direita do martelo, invisível: cada barra põe nela o que enche
}

local HammerBar = {}

function HammerBar.createFrame(size: UDim2, position: UDim2, color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

local createFrame = HammerBar.createFrame

-- O martelo, inclinado: a cabeça atravessada no alto do cabo
local function createIcon(parent: Instance)
	local icon =
		createFrame(UDim2.new(0, BAR.IconWidth, 1, 0), UDim2.fromScale(0, 0), BAR.IconColor, parent)
	icon.BackgroundTransparency = 1
	icon.Rotation = -40

	createFrame(UDim2.fromScale(0.16, 0.6), UDim2.fromScale(0.42, 0.3), BAR.IconColor, icon)
	createFrame(UDim2.fromScale(0.68, 0.28), UDim2.fromScale(0.16, 0.12), BAR.IconColor, icon)
end

function HammerBar.create(name: string): HammerBar
	local billboard = Instance.new("BillboardGui")
	billboard.Name = name
	billboard.Size = BAR.Size
	billboard.MaxDistance = BAR.MaxDistance

	local background =
		createFrame(UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), BAR.BackgroundColor, billboard)
	background.BackgroundTransparency = BAR.BackgroundTransparency
	createIcon(background)

	local track = createFrame(
		UDim2.new(1, -(BAR.IconWidth + BAR.Padding), 1, -BAR.Padding * 3),
		UDim2.fromOffset(BAR.IconWidth, BAR.Padding * 1.5),
		BAR.EmptyColor,
		background
	)
	track.BackgroundTransparency = 1

	return { billboard = billboard, track = track }
end

return table.freeze(HammerBar)
