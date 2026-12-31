--!strict
-- Se o jogador local está correndo, os avisos das ações que interrompem a corrida e as que estão
-- com o botão ou o dedo segurado.

local isSprinting = false
local interrupted = Instance.new("BindableEvent")
local heldActions: { [string]: true } = {}

local SprintState = {}

function SprintState.isSprinting(): boolean
	return isSprinting
end

-- Só o controlador da corrida chama: é ele quem decide se dá para correr
function SprintState.setSprinting(value: boolean)
	isSprinting = value
end

function SprintState.setActionHeld(owner: string, isHeld: boolean)
	heldActions[owner] = if isHeld then true else nil
end

function SprintState.isActionHeld(): boolean
	return next(heldActions) ~= nil
end

function SprintState.interrupt()
	interrupted:Fire()
end

function SprintState.onInterrupted(callback: () -> ()): RBXScriptConnection
	return interrupted.Event:Connect(callback)
end

return table.freeze(SprintState)
