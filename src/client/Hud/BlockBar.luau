--!strict
-- Barra reta nos mesmos blocos do placar e do widget de XP (UiConfig.HudBox): um bloco escuro, o
-- trilho e o preenchimento liso, sem canto arredondado nem contorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudBox = require(script.Parent.HudBox)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local box = UiConfig.HudBox

type State = {
	_fill: Frame,
}

local BlockBar = {}
BlockBar.__index = BlockBar

export type BlockBar = typeof(setmetatable({} :: State, BlockBar))

local function createFrame(parent: Instance, name: string, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

-- O tamanho pedido é o do bloco; o trilho fica "padding" para dentro
function BlockBar.new(
	parent: Instance,
	position: UDim2,
	size: Vector2,
	padding: number,
	color: Color3
): BlockBar
	local block = HudBox.createBox(parent, 0, size.X, box.Color)
	block.Position = position
	block.Size = UDim2.fromOffset(size.X, size.Y)

	local track = createFrame(block, "Track", UiConfig.CardColor)
	track.Position = UDim2.fromOffset(padding, padding)
	track.Size = UDim2.new(1, -padding * 2, 1, -padding * 2)

	local self = setmetatable({ _fill = createFrame(track, "Fill", color) }, BlockBar)
	self:setFraction(1)

	return self
end

function BlockBar.setFraction(self: BlockBar, fraction: number)
	local clamped = math.clamp(fraction, 0, 1)
	self._fill.Visible = clamped > 0
	self._fill.Size = UDim2.fromScale(clamped, 1)
end

function BlockBar.setColor(self: BlockBar, color: Color3)
	self._fill.BackgroundColor3 = color
end

return BlockBar
