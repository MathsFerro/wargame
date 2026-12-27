--!strict
-- Lista do que rendeu o total da sequência, abaixo da barra de tempo. Cada linha some sozinha.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local COINS = CombatHudConfig.CoinReward
local CONFIG = CombatHudConfig.RewardList
local FADE = TweenInfo.new(CONFIG.FadeDuration, Enum.EasingStyle.Linear)

type State = {
	_container: Frame,
	_lines: { TextLabel },
	_lifetime: number,
	_order: number,
}

local RewardList = {}
RewardList.__index = RewardList

export type RewardList = typeof(setmetatable({} :: State, RewardList))

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "RewardList"
	container.Position =
		UDim2.new(0.5, COINS.Offset.X, 0.5, COINS.Offset.Y + CONFIG.GapBelowTotal)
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
	label.Font = Enum.Font.GothamBold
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

local function removeLine(self: RewardList, line: TextLabel)
	local index = table.find(self._lines, line)
	if not index then
		return
	end

	table.remove(self._lines, index)
	line:Destroy()
end

local function scheduleFade(self: RewardList, line: TextLabel)
	task.delay(self._lifetime - CONFIG.FadeDuration, function()
		-- Já saiu pelo limite de linhas ou pelo reset
		if not line.Parent then
			return
		end

		local stroke = line:FindFirstChildOfClass("UIStroke")
		if stroke then
			TweenService:Create(stroke, FADE, { Transparency = 1 }):Play()
		end

		local fade = TweenService:Create(line, FADE, { TextTransparency = 1 })
		fade.Completed:Once(function()
			removeLine(self, line)
		end)
		fade:Play()
	end)
end

-- lifetime é quanto cada linha fica na tela, contando o esmaecimento
function RewardList.new(parent: Instance, lifetime: number): RewardList
	return setmetatable({
		_container = createContainer(parent),
		_lines = {},
		_lifetime = lifetime,
		_order = 0,
	}, RewardList)
end

function RewardList.add(self: RewardList, text: string)
	self._order += 1
	local line = createLine(text, self._container)
	line.LayoutOrder = self._order
	table.insert(self._lines, line)

	if #self._lines > CONFIG.MaxLines then
		removeLine(self, self._lines[1])
	end
	scheduleFade(self, line)
end

function RewardList.clear(self: RewardList)
	for _, line in self._lines do
		line:Destroy()
	end
	table.clear(self._lines)
end

function RewardList.Destroy(self: RewardList)
	self:clear()
	self._container:Destroy()
end

return RewardList
