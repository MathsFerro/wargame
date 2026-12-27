--!strict
-- A construção escolhida no menu do martelo. Vale para a sessão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)

local order = ConstructionConfig.Order
local index = 1
local changed = Instance.new("BindableEvent")

local ConstructionSelection = {}

function ConstructionSelection.get(): ConstructionConfig.Construction
	return ConstructionConfig.Catalog[order[index]]
end

-- 1 avança e -1 volta, dando a volta nas pontas
function ConstructionSelection.step(direction: number)
	index = (index - 1 + direction) % #order + 1
	changed:Fire()
end

function ConstructionSelection.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(ConstructionSelection)
