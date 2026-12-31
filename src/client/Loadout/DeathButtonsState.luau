--!strict
-- Onde está a linha de botões da tela de morte, para quem precisa não a cobrir.

-- Em pixels, do topo da área segura da tela
export type Bounds = { top: number, bottom: number }

local bounds: Bounds? = nil
local changed = Instance.new("BindableEvent")

local DeathButtonsState = {}

-- nil com a linha escondida
function DeathButtonsState.getBounds(): Bounds?
	return bounds
end

function DeathButtonsState.setBounds(value: Bounds?)
	bounds = value
	changed:Fire()
end

function DeathButtonsState.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(DeathButtonsState)
