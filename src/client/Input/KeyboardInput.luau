--!strict
-- Diz se o jogador está usando mouse e teclado, que é quando as teclas na tela fazem sentido.

local UserInputService = game:GetService("UserInputService")

local KeyboardInput = {}

local function isPreferred(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end

-- Chama na hora e a cada troca
function KeyboardInput.observe(callback: (isKeyboard: boolean) -> ()): RBXScriptConnection
	callback(isPreferred())

	return UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		callback(isPreferred())
	end)
end

return table.freeze(KeyboardInput)
