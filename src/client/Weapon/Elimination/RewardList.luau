--!strict
-- Lista do que rendeu recompensa, abaixo da barra de tempo. Cada linha some sozinha.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local COINS = CombatHudConfig.CoinReward
local CONFIG = CombatHudConfig.RewardList
local FADE = TweenInfo.new(CONFIG.FadeDuration, Enum.EasingStyle.Linear)
-- Somado à ordem das linhas que acumulam, para ficarem sempre abaixo das demais
local STACK_ORDER_OFFSET = 1000000

-- Linha que soma os ganhos de uma mesma origem enquanto está na tela
type Stack = { line: TextLabel, amount: number }

type State = {
	_container: Frame,
	_lines: { TextLabel },
	_fades: { [TextLabel]: { thread: thread?, tweens: { Tween } } },
	_stacks: { [string]: Stack },
	_lifetime: number,
	_order: number,
}

local RewardList = {}
RewardList.__index = RewardList

export type RewardList = typeof(setmetatable({} :: State, RewardList))

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "RewardList"
	container.Position = UDim2.new(0.5, COINS.Offset.X, 0.5, COINS.Offset.Y + CONFIG.GapBelowTotal)
	container.AutomaticSize = Enum.AutomaticSize.XY
	container.BackgroundTransparency = 1
	container.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = container

	return container
end

-- text aceita RichText: quem chama escapa o que vier de jogador
local function createLine(text: string, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Reward"
	-- A largura acompanha o texto, para o nome nunca ser cortado
	label.Size = UDim2.fromOffset(0, CONFIG.LineHeight)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.TitleFont
	label.TextSize = CONFIG.TextSize
	label.TextColor3 = CONFIG.Color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.RichText = true
	label.Text = text
	label.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = COINS.OutlineColor
	stroke.Thickness = CONFIG.OutlineThickness
	stroke.Parent = label

	return label
end

local function cancelFade(self: RewardList, line: TextLabel)
	local fade = self._fades[line]
	if not fade then
		return
	end

	self._fades[line] = nil
	if fade.thread and coroutine.status(fade.thread) == "suspended" then
		task.cancel(fade.thread)
	end
	for _, tween in fade.tweens do
		tween:Cancel()
	end
end

local function removeLine(self: RewardList, line: TextLabel)
	cancelFade(self, line)
	for key, stack in self._stacks do
		if stack.line == line then
			self._stacks[key] = nil
		end
	end

	local index = table.find(self._lines, line)
	if not index then
		return
	end

	table.remove(self._lines, index)
	line:Destroy()
end

local function scheduleFade(self: RewardList, line: TextLabel)
	local fade = { thread = nil :: thread?, tweens = {} :: { Tween } }
	self._fades[line] = fade

	fade.thread = task.delay(self._lifetime - CONFIG.FadeDuration, function()
		local stroke = line:FindFirstChildOfClass("UIStroke")
		if stroke then
			table.insert(fade.tweens, TweenService:Create(stroke, FADE, { Transparency = 1 }))
		end

		local textFade = TweenService:Create(line, FADE, { TextTransparency = 1 })
		textFade.Completed:Once(function(state)
			-- Cancelado quando um ganho novo renova a linha
			if state == Enum.PlaybackState.Completed then
				removeLine(self, line)
			end
		end)
		table.insert(fade.tweens, textFade)

		for _, tween in fade.tweens do
			tween:Play()
		end
	end)
end

-- lifetime é quanto cada linha fica na tela, contando o esmaecimento
function RewardList.new(parent: Instance, lifetime: number): RewardList
	return setmetatable({
		_container = createContainer(parent),
		_lines = {},
		_fades = {},
		_stacks = {},
		_lifetime = lifetime,
		_order = 0,
	}, RewardList)
end

-- Ao estourar o limite, sai a mais antiga que não acumula, para a soma não se perder
local function findOldestLine(self: RewardList): TextLabel
	for _, line in self._lines do
		if line.LayoutOrder < STACK_ORDER_OFFSET then
			return line
		end
	end

	return self._lines[1]
end

function RewardList.add(self: RewardList, text: string): TextLabel
	self._order += 1
	local line = createLine(text, self._container)
	line.LayoutOrder = self._order
	table.insert(self._lines, line)

	if #self._lines > CONFIG.MaxLines then
		removeLine(self, findOldestLine(self))
	end
	scheduleFade(self, line)

	return line
end

-- Soma na linha da mesma origem, se ela ainda está na tela, e renova o tempo dela.
-- format recebe o total e devolve o texto
function RewardList.stack(
	self: RewardList,
	key: string,
	amount: number,
	format: (total: number) -> string
)
	local stack = self._stacks[key]
	if not stack then
		local line = self:add(format(amount))
		line.LayoutOrder += STACK_ORDER_OFFSET
		self._stacks[key] = { line = line, amount = amount }
		return
	end

	stack.amount += amount
	stack.line.Text = format(stack.amount)
	stack.line.TextTransparency = 0
	cancelFade(self, stack.line)
	local stroke = stack.line:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Transparency = 0
	end
	scheduleFade(self, stack.line)
end

function RewardList.clear(self: RewardList)
	while self._lines[1] do
		removeLine(self, self._lines[1])
	end
end

function RewardList.Destroy(self: RewardList)
	self:clear()
	self._container:Destroy()
end

return RewardList
