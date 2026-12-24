--!strict
-- Diz se o jogador está usando toque, que é quando os botões na tela fazem sentido.

local UserInputService = game:GetService("UserInputService")

local TouchInput = {}

local function isPreferred(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Chama na hora e a cada troca, como ao plugar um mouse no tablet
function TouchInput.observe(callback: (isTouch: boolean) -> ()): RBXScriptConnection
	callback(isPreferred())

	return UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		callback(isPreferred())
	end)
end

return TouchInput
