--!strict
-- Posição dos botões de toque: no celular eles se rearranjam em volta da barra e do pulo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)

local TouchButtonLayout = {}

local function getCamera(): Camera
	while not workspace.CurrentCamera do
		workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	end

	return workspace.CurrentCamera :: Camera
end

-- basePosition é a posição no tablet, a partir do canto inferior direito. Reaplica quando a
-- tela muda de tamanho
function TouchButtonLayout.observe(button: GuiObject, basePosition: UDim2): RBXScriptConnection
	local camera = getCamera()

	local function apply()
		local config = InventoryConfig.TouchButtons
		local size = camera.ViewportSize
		local isPhone = math.min(size.X, size.Y) <= config.PhoneMaxAxis
		local phonePosition = config.PhonePositions[button.Name]
		button.Position = if isPhone and phonePosition then phonePosition else basePosition
	end

	apply()

	return camera:GetPropertyChangedSignal("ViewportSize"):Connect(apply)
end

return table.freeze(TouchButtonLayout)
