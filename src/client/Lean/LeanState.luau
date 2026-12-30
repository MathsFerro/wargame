--!strict
-- A inclinação do jogador local, para a pose, a câmera e a corrida, e o pedido de endireitar da
-- corrida.

local isLeaning = false
local offset = 0 -- de -1 (esquerda) a 1 (direita), já suavizado
local cancelRequested = Instance.new("BindableEvent")

local LeanState = {}

function LeanState.isLeaning(): boolean
	return isLeaning
end

function LeanState.getOffset(): number
	return offset
end

-- Só o controlador da inclinação chama os dois: é ele quem decide
function LeanState.setLeaning(value: boolean)
	isLeaning = value
end

function LeanState.setOffset(value: number)
	offset = value
end

function LeanState.requestCancel()
	cancelRequested:Fire()
end

function LeanState.onCancelRequested(callback: () -> ()): RBXScriptConnection
	return cancelRequested.Event:Connect(callback)
end

return table.freeze(LeanState)
