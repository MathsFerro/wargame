--!strict
-- Posição e tamanho dos botões de toque: no celular eles se rearranjam em volta da barra e do
-- pulo; em tela grande, crescem sem entrar na área do pulo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

local TouchButtonLayout = {}

-- O pulo do Roblox não cresce com a tela. Os botões maiores não cabem mais embaixo dele, então o
-- conjunto inteiro vai para a esquerda até o "Fire" passar do pulo, mantendo os vãos entre eles
local function findJumpShift(scale: number): number
	if scale <= 1 then
		return 0
	end

	local fireDistance = -TouchButtonConfig.Buttons.Fire.Position.X.Offset * scale
	local jumpEdge = TouchButtonConfig.JumpReach + TouchButtonConfig.JumpGap * scale

	return math.max(jumpEdge - fireDistance, 0)
end

local function computePosition(name: string): UDim2
	local settings = TouchButtonConfig.Buttons[name]
	local size = (workspace.CurrentCamera :: Camera).ViewportSize
	if math.min(size.X, size.Y) <= TouchButtonConfig.PhoneMaxAxis then
		return settings.PhonePosition
	end

	local scale = ScreenScaleModule.getScale()
	local position = settings.Position
	local x = position.X.Offset * scale - findJumpShift(scale)

	return UDim2.new(1, x, 1, position.Y.Offset * scale)
end

-- A posição vem do nome do botão. Reaplica quando a tela muda de tamanho
function TouchButtonLayout.observe(button: GuiObject): RBXScriptConnection
	-- Cresce a partir da âncora, o canto inferior direito
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = button

	return ScreenScaleModule.observe(function()
		uiScale.Scale = ScreenScaleModule.getScale()
		button.Position = computePosition(button.Name)
	end)
end

return table.freeze(TouchButtonLayout)
