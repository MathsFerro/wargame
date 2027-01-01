--!strict
-- A faixa livre abaixo da janela de resultado, para quem precisa não a cobrir.

-- Em pixels, nas coordenadas de AbsolutePosition. A largura é a da janela
export type FreeArea = { top: number, bottom: number, width: number }

local freeArea: FreeArea? = nil
local changed = Instance.new("BindableEvent")

local MatchResultState = {}

-- nil com a tela de resultado escondida
function MatchResultState.getFreeArea(): FreeArea?
	return freeArea
end

function MatchResultState.setFreeArea(value: FreeArea?)
	freeArea = value
	changed:Fire()
end

function MatchResultState.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(MatchResultState)
