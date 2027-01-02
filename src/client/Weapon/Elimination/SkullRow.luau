--!strict
-- Caveiras de uma sequência de eliminações, lado a lado abaixo da mira. A fileira se recentra a
-- cada caveira nova, que aparece grande e torta e assenta no lugar. Passando do limite, as
-- caveiras se juntam em uma só, com o total ao lado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local CONFIG = CombatHudConfig.KillIcon
local COUNTER_FORMAT = "x%d"
local OUTLINE_STEPS = 8
-- Com o contador ao lado, a caveira recua para o conjunto continuar centrado na mira
local MERGED_OFFSET_X = -(CONFIG.CounterGap + CONFIG.CounterWidth) / 2

type Skull = {
	holder: Frame,
	offsetX: SpringModule.Spring<number>,
	pop: SpringModule.Spring<number>,
}

type State = {
	_container: Frame,
	_skulls: { Skull },
	_counter: TextLabel?,
	_count: number,
	_shrink: SpringModule.Spring<number>,
}

local SkullRow = {}
SkullRow.__index = SkullRow

export type SkullRow = typeof(setmetatable({} :: State, SkullRow))

local function createImage(parent: Instance, offset: Vector2, color: Color3)
	local image = Instance.new("ImageLabel")
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromOffset(offset.X, offset.Y)
	image.Size = UDim2.fromOffset(CONFIG.Size, CONFIG.Size)
	image.BackgroundTransparency = 1
	image.Image = CONFIG.Image
	image.ImageColor3 = color
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = parent
end

local function createSkullInstance(parent: Instance): Skull
	-- Um ponto, para a escala e o giro partirem do meio da caveira
	local holder = Instance.new("Frame")
	holder.Name = "Skull"
	holder.Size = UDim2.fromOffset(0, 0)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	-- O contorno primeiro, para ficar por baixo
	for step = 1, OUTLINE_STEPS do
		local angle = step / OUTLINE_STEPS * math.pi * 2
		local offset = Vector2.new(math.cos(angle), math.sin(angle)) * CONFIG.OutlineThickness
		createImage(holder, offset, CONFIG.OutlineColor)
	end
	createImage(holder, Vector2.zero, CONFIG.Color)

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = holder

	local offsetX = SpringModule.new(0, CONFIG.Spring)
	offsetX:Bind(function(value)
		holder.Position = UDim2.fromOffset(value, 0)
	end)

	-- 1 no instante em que aparece, 0 assentada
	local pop = SpringModule.new(0, CONFIG.Spring)
	pop:Bind(function(value)
		uiScale.Scale = 1 + (CONFIG.StartScale - 1) * value
		holder.Rotation = CONFIG.StartRotation * value
	end)

	return { holder = holder, offsetX = offsetX, pop = pop }
end

local function createCounter(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Counter"
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.fromOffset(CONFIG.Size / 2 + CONFIG.CounterGap, 0)
	label.Size = UDim2.fromOffset(CONFIG.CounterWidth, CONFIG.Size)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.TitleFont
	label.TextSize = CONFIG.CounterTextSize
	label.TextColor3 = CONFIG.Color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = CONFIG.OutlineColor
	stroke.Thickness = CONFIG.OutlineThickness
	stroke.Parent = label

	return label
end

local function popSkull(skull: Skull)
	skull.pop:SetPosition(1)
	skull.pop:SetTarget(0)
end

local function destroySkulls(skulls: { Skull })
	for _, skull in skulls do
		skull.offsetX:Destroy()
		skull.pop:Destroy()
		skull.holder:Destroy()
	end
	table.clear(skulls)
end

local function getOffsetX(index: number, total: number): number
	return (index - (total + 1) / 2) * CONFIG.Spacing
end

-- A tela do pai precisa cobrir a janela inteira, para o centro coincidir com o da mira
function SkullRow.new(parent: Instance): SkullRow
	local container = Instance.new("Frame")
	container.Name = "SkullRow"
	container.Position = UDim2.new(0.5, 0, 0.5, CONFIG.OffsetY)
	container.Size = UDim2.fromOffset(0, 0)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = container

	local shrink = SpringModule.new(1, CONFIG.Spring)
	shrink:Bind(function(value)
		-- A mola ultrapassa o zero ao encolher
		uiScale.Scale = math.max(value, 0)
	end)

	return setmetatable({
		_container = container,
		_skulls = {},
		_counter = nil :: TextLabel?,
		_count = 0,
		_shrink = shrink,
	}, SkullRow)
end

local function addToRow(self: SkullRow)
	local skull = createSkullInstance(self._container)
	table.insert(self._skulls, skull)

	local total = #self._skulls
	skull.offsetX:SetPosition(getOffsetX(total, total))
	for index, other in self._skulls do
		other.offsetX:SetTarget(getOffsetX(index, total))
	end
	popSkull(skull)
end

-- As caveiras da fileira somem na hora, no lugar de uma só
local function mergeSkulls(self: SkullRow): TextLabel
	destroySkulls(self._skulls)

	local merged = createSkullInstance(self._container)
	merged.offsetX:SetPosition(MERGED_OFFSET_X)
	self._skulls = { merged }

	local counter = createCounter(merged.holder)
	self._counter = counter
	return counter
end

function SkullRow.add(self: SkullRow)
	-- Desfaz a saída, caso a eliminação chegue enquanto a fileira encolhe
	self._shrink:SetPosition(1)
	self._shrink:SetTarget(1)

	self._count += 1
	if self._count <= CONFIG.MergeAbove then
		addToRow(self)
		return
	end

	local counter = self._counter or mergeSkulls(self)
	counter.Text = string.format(COUNTER_FORMAT, self._count)
	popSkull(self._skulls[1])
end

function SkullRow.shrink(self: SkullRow)
	self._shrink:SetTarget(0)
end

function SkullRow.clear(self: SkullRow)
	destroySkulls(self._skulls)
	self._counter = nil
	self._count = 0
end

function SkullRow.Destroy(self: SkullRow)
	self:clear()
	self._shrink:Destroy()
	self._container:Destroy()
end

return SkullRow
