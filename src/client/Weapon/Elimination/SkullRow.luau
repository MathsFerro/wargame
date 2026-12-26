--!strict
-- Caveiras de uma sequência de eliminações, lado a lado abaixo da mira. A fileira se recentra a
-- cada caveira nova, que aparece grande e torta e assenta no lugar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local createSkull = require(script.Parent.createSkull)

local CONFIG = CombatHudConfig.KillIcon

type Skull = {
	holder: Frame,
	offsetX: SpringModule.Spring<number>,
	pop: SpringModule.Spring<number>,
}

type State = {
	_container: Frame,
	_skulls: { Skull },
	_shrink: SpringModule.Spring<number>,
}

local SkullRow = {}
SkullRow.__index = SkullRow

export type SkullRow = typeof(setmetatable({} :: State, SkullRow))

local function createSkullInstance(parent: Instance): Skull
	-- Um ponto, para a escala e o giro partirem do meio da caveira
	local holder = Instance.new("Frame")
	holder.Name = "Skull"
	holder.Size = UDim2.fromOffset(0, 0)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	createSkull(holder)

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

	return setmetatable({ _container = container, _skulls = {}, _shrink = shrink }, SkullRow)
end

-- Com a fileira cheia, só a última caveira pula de novo
function SkullRow.add(self: SkullRow)
	-- Desfaz a saída, caso a eliminação chegue enquanto a fileira encolhe
	self._shrink:SetPosition(1)
	self._shrink:SetTarget(1)

	local isFull = #self._skulls >= CONFIG.MaxSkulls
	if not isFull then
		local skull = createSkullInstance(self._container)
		table.insert(self._skulls, skull)
		skull.offsetX:SetPosition(getOffsetX(#self._skulls, #self._skulls))
	end

	local total = #self._skulls
	for index, skull in self._skulls do
		skull.offsetX:SetTarget(getOffsetX(index, total))
	end

	local newest = self._skulls[total]
	newest.pop:SetPosition(1)
	newest.pop:SetTarget(0)
end

function SkullRow.shrink(self: SkullRow)
	self._shrink:SetTarget(0)
end

function SkullRow.clear(self: SkullRow)
	for _, skull in self._skulls do
		skull.offsetX:Destroy()
		skull.pop:Destroy()
		skull.holder:Destroy()
	end
	table.clear(self._skulls)
end

function SkullRow.Destroy(self: SkullRow)
	self:clear()
	self._shrink:Destroy()
	self._container:Destroy()
end

return SkullRow
