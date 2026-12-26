--!strict
-- Se o jogador local está mirando pela arma, e os pedidos de fora para alternar ou desfazer.

local isAiming = false
local changed = Instance.new("BindableEvent")
local toggleRequested = Instance.new("BindableEvent")
local cancelRequested = Instance.new("BindableEvent")

local AimDownSightsState = {}

function AimDownSightsState.isAiming(): boolean
	return isAiming
end

-- Só o controlador da mira chama: é ele quem decide se dá para mirar
function AimDownSightsState.setAiming(value: boolean)
	if value == isAiming then
		return
	end

	isAiming = value
	changed:Fire()
end

function AimDownSightsState.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

function AimDownSightsState.requestToggle()
	toggleRequested:Fire()
end

function AimDownSightsState.onToggleRequested(callback: () -> ()): RBXScriptConnection
	return toggleRequested.Event:Connect(callback)
end

function AimDownSightsState.requestCancel()
	cancelRequested:Fire()
end

function AimDownSightsState.onCancelRequested(callback: () -> ()): RBXScriptConnection
	return cancelRequested.Event:Connect(callback)
end

return table.freeze(AimDownSightsState)
