--!strict
-- Pedidos de outras features à câmera de morte.

local stopRequested = Instance.new("BindableEvent")

local DeathCamState = {}

-- A câmera fica onde está, sem acompanhar nem destacar o eliminador
function DeathCamState.stopFollowing()
	stopRequested:Fire()
end

function DeathCamState.onStopRequested(callback: () -> ()): RBXScriptConnection
	return stopRequested.Event:Connect(callback)
end

return table.freeze(DeathCamState)
