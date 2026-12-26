--!strict
-- Moedas da sequência, à direita e acima da mira. Só visual. A cada eliminação o total sobe
-- contando e pula.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local CONFIG = CombatHudConfig.CoinReward
local TOTAL_FORMAT = "+%d Coins"

type State = {
	_total: TextLabel,
	_count: SpringModule.Spring<number>,
	_bump: SpringModule.Spring<number>,
}

local CoinReward = {}
CoinReward.__index = CoinReward

export type CoinReward = typeof(setmetatable({} :: State, CoinReward))

local function createTotalLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "CoinTotal"
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.new(0.5, CONFIG.Offset.X, 0.5, CONFIG.Offset.Y)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = CONFIG.TextSize
	label.TextColor3 = CONFIG.Color
	label.Visible = false
	label.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = CONFIG.OutlineColor
	stroke.Thickness = CONFIG.OutlineThickness
	stroke.Parent = label

	return label
end

function CoinReward.new(parent: Instance): CoinReward
	local total = createTotalLabel(parent)

	local totalScale = Instance.new("UIScale")
	totalScale.Parent = total

	local bump = SpringModule.new(1, CONFIG.PopSpring)
	bump:Bind(function(value)
		totalScale.Scale = math.max(value, 0)
	end)

	local count = SpringModule.new(0, CONFIG.CountSpring)
	count:Bind(function(value)
		total.Text = string.format(TOTAL_FORMAT, math.round(value))
	end)

	return setmetatable({ _total = total, _count = count, _bump = bump }, CoinReward)
end

-- streak é a posição desta eliminação na sequência, a partir de 1
function CoinReward.add(self: CoinReward, streak: number)
	local amount = streak * CONFIG.PerElimination
	local isFirst = streak == 1

	-- A primeira já aparece com o valor cheio, sem contar a partir da sequência anterior
	if isFirst then
		self._count:SetPosition(amount)
		self._total.Text = string.format(TOTAL_FORMAT, amount)
	end
	self._count:SetTarget(amount)

	self._total.Visible = true
	self._bump:SetPosition(if isFirst then CONFIG.StartScale else CONFIG.BumpScale)
	self._bump:SetTarget(1)
end

function CoinReward.shrink(self: CoinReward)
	self._bump:SetTarget(0)
end

function CoinReward.hide(self: CoinReward)
	self._total.Visible = false
end

function CoinReward.Destroy(self: CoinReward)
	self._count:Destroy()
	self._bump:Destroy()
	self._total:Destroy()
end

return CoinReward
