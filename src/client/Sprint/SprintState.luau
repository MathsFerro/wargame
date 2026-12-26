--!strict
-- Se o jogador local está correndo, e os avisos das ações que interrompem a corrida.

local isSprinting = false
local interrupted = Instance.new("BindableEvent")

local SprintState = {}

function SprintState.isSprinting(): boolean
	return isSprinting
end

-- Só o controlador da corrida chama: é ele quem decide se dá para correr
function SprintState.setSprinting(value: boolean)
	isSprinting = value
end

function SprintState.interrupt()
	interrupted:Fire()
end

function SprintState.onInterrupted(callback: () -> ()): RBXScriptConnection
	return interrupted.Event:Connect(callback)
end

return table.freeze(SprintState)
