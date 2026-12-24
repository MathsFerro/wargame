--!strict
-- Contador provisório de blocos.

local TEXT_COLOR = Color3.new(1, 1, 1)
local TEXT_SIZE = 20
local LABEL_SIZE = UDim2.fromOffset(160, TEXT_SIZE)
-- Acima do contador de munição e da barra de itens do Roblox
local LABEL_POSITION = UDim2.new(0.5, 0, 1, -115)

type State = {
	_screen: ScreenGui,
	_label: TextLabel,
	_hint: TextLabel,
}

local BlockCounterHud = {}
BlockCounterHud.__index = BlockCounterHud

export type BlockCounterHud = typeof(setmetatable({} :: State, BlockCounterHud))

function BlockCounterHud.new(playerGui: Instance): BlockCounterHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "BlockCounter"
	screen.ResetOnSpawn = false
	screen.Enabled = false
	screen.Parent = playerGui

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = LABEL_POSITION
	label.Size = LABEL_SIZE
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = ""
	label.TextColor3 = TEXT_COLOR
	label.TextSize = TEXT_SIZE
	label.TextStrokeTransparency = 0.5
	label.Parent = screen

	-- Diagnóstico temporário, preenchido só no Studio
	local hint = label:Clone()
	hint.Position = LABEL_POSITION - UDim2.fromOffset(0, TEXT_SIZE * 2)
	hint.TextSize = TEXT_SIZE - 4
	hint.Parent = screen

	return setmetatable({ _screen = screen, _label = label, _hint = hint }, BlockCounterHud)
end

function BlockCounterHud.setHint(self: BlockCounterHud, hint: string)
	self._hint.Text = hint
end

function BlockCounterHud.setCount(self: BlockCounterHud, count: number, limit: number)
	self._label.Text = `Blocks: {count} / {limit}`
end

function BlockCounterHud.setVisible(self: BlockCounterHud, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function BlockCounterHud.Destroy(self: BlockCounterHud)
	self._screen:Destroy()
end

return BlockCounterHud
