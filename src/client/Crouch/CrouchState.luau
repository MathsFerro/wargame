--!strict
-- O agachar do jogador local, para quem precisa reagir a ele, e o pedido de levantar da corrida.

local isCrouching = false
local isCommanded = false
local standRequested = Instance.new("BindableEvent")

local CrouchState = {}

function CrouchState.isCrouching(): boolean
	return isCrouching
end

-- Ctrl ou botão mandando agachar. Sob um teto, dá para estar agachado sem o comando
function CrouchState.isCommanded(): boolean
	return isCommanded
end

-- Só o controlador do agachar chama os dois: é ele quem decide
function CrouchState.setCrouching(value: boolean)
	isCrouching = value
end

function CrouchState.setCommanded(value: boolean)
	isCommanded = value
end

function CrouchState.requestStand()
	standRequested:Fire()
end

function CrouchState.onStandRequested(callback: () -> ()): RBXScriptConnection
	return standRequested.Event:Connect(callback)
end

return table.freeze(CrouchState)
