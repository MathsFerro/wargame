--!strict
-- Avisa que uma área da tela de loadout mudou de tamanho só depois de ela parar de mudar: arrastar a
-- borda da janela no PC não refaz as miniaturas a cada passo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)

local LoadoutResize = {}

-- Devolve a função que para de observar e descarta o aviso pendente
function LoadoutResize.observe(area: GuiObject, callback: () -> ()): () -> ()
	local pending: thread? = nil

	local function cancelPending()
		if pending then
			task.cancel(pending)
			pending = nil
		end
	end

	local connection = area:GetPropertyChangedSignal("Size"):Connect(function()
		cancelPending()
		pending = task.delay(LoadoutConfig.Screen.ResizeDelay, function()
			pending = nil
			callback()
		end)
	end)

	return function()
		connection:Disconnect()
		cancelPending()
	end
end

return table.freeze(LoadoutResize)
