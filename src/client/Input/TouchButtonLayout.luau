--!strict
-- Posição e tamanho dos botões de toque: no celular eles se rearranjam em volta da barra e do
-- pulo; em tela grande, crescem sem entrar na área do pulo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local TouchButtonLayout = {}

-- O pulo do Roblox não cresce com a tela. Os botões maiores não cabem mais embaixo dele, então o
-- conjunto inteiro vai para a esquerda até o "Fire" passar do pulo, mantendo os vãos entre eles
local function findJumpShift(scale: number): number
	if scale <= 1 then
		return 0
	end

	local config = InventoryConfig.TouchButtons
	local fireDistance = -config.FirePosition.X.Offset * scale

	return math.max(config.JumpReach + config.JumpGap * scale - fireDistance, 0)
end

local function computePosition(name: string, basePosition: UDim2): UDim2
	local config = InventoryConfig.TouchButtons
	local size = (workspace.CurrentCamera :: Camera).ViewportSize
	local isPhone = math.min(size.X, size.Y) <= config.PhoneMaxAxis
	local phonePosition = config.PhonePositions[name]
	if isPhone and phonePosition then
		return phonePosition
	end

	local scale = ScreenScaleModule.getScale()
	local x = basePosition.X.Offset * scale - findJumpShift(scale)

	return UDim2.new(1, x, 1, basePosition.Y.Offset * scale)
end

-- basePosition é a posição no tablet, a partir do canto inferior direito. Reaplica quando a
-- tela muda de tamanho
function TouchButtonLayout.observe(button: GuiObject, basePosition: UDim2): RBXScriptConnection
	-- Cresce a partir da âncora, o canto inferior direito
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = button

	return ScreenScaleModule.observe(function()
		uiScale.Scale = ScreenScaleModule.getScale()
		button.Position = computePosition(button.Name, basePosition)
	end)
end

return table.freeze(TouchButtonLayout)
