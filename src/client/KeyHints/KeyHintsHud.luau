--!strict
-- Linhas de texto no canto inferior direito. Só desenha: quem decide o que aparece é o controller.
-- Nenhum elemento é botão, então não captura cliques nem toques.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KeyHintsConfig = require(ReplicatedStorage.Shared.KeyHintsConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

type State = {
	_screen: ScreenGui,
	_labels: { TextLabel },
}

local KeyHintsHud = {}
KeyHintsHud.__index = KeyHintsHud

export type KeyHintsHud = typeof(setmetatable({} :: State, KeyHintsHud))

local function createList(parent: Instance): Frame
	local list = Instance.new("Frame")
	list.AnchorPoint = Vector2.new(1, 1)
	list.Position = UDim2.new(1, -KeyHintsConfig.MarginRight, 1, -KeyHintsConfig.MarginBottom)
	list.Size = UDim2.fromOffset(KeyHintsConfig.Width, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.BackgroundTransparency = 1
	list.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	return list
end

local function createLabel(text: string, order: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, KeyHintsConfig.LineHeight)
	label.LayoutOrder = order
	label.BackgroundTransparency = 1
	label.FontFace = KeyHintsConfig.Font
	label.Text = text
	label.TextColor3 = KeyHintsConfig.TextColor
	label.TextSize = KeyHintsConfig.TextSize
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Visible = false
	label.Parent = parent

	local outline = Instance.new("UIStroke")
	outline.Color = KeyHintsConfig.StrokeColor
	outline.Thickness = KeyHintsConfig.StrokeThickness
	outline.Parent = label

	return label
end

-- As linhas nascem escondidas
function KeyHintsHud.new(playerGui: Instance): KeyHintsHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "KeyHints"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets

	local list = createList(ScreenScaleModule.createRoot(screen))
	local labels = {}
	for index, line in KeyHintsConfig.Lines do
		labels[index] = createLabel(line.Text, index, list)
	end

	screen.Parent = playerGui

	return setmetatable({
		_screen = screen,
		_labels = labels,
	}, KeyHintsHud)
end

-- O índice é o da linha no KeyHintsConfig.Lines
function KeyHintsHud.setLineVisible(self: KeyHintsHud, index: number, isVisible: boolean)
	self._labels[index].Visible = isVisible
end

function KeyHintsHud.Destroy(self: KeyHintsHud)
	self._screen:Destroy()
end

return KeyHintsHud
