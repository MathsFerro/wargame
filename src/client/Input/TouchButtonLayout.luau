--!strict
-- Posição e tamanho dos botões de toque: no celular eles se rearranjam em volta da barra e do
-- pulo e encolhem com a tela; em tela grande, crescem sem entrar na área do pulo.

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

-- O pulo não encolhe: quem fica à esquerda dele mantém a distância até a borda dele, e a coluna
-- acima dele mantém a distância até o topo
local function computePhonePosition(position: UDim2, scale: number): UDim2
	local jump = TouchButtonConfig.PhoneJumpArea
	local right, bottom = -position.X.Offset, -position.Y.Offset
	if right >= jump.X then
		return UDim2.new(1, -(jump.X + (right - jump.X) * scale), 1, -bottom * scale)
	end

	return UDim2.new(1, -right * scale, 1, -(jump.Y + (bottom - jump.Y) * scale))
end

local function computePosition(name: string): UDim2
	local settings = TouchButtonConfig.Buttons[name]
	local scale = ScreenScaleModule.getScale()
	if ScreenScaleModule.isPhone() then
		return computePhonePosition(settings.PhonePosition, scale)
	end

	local position = settings.Position
	local x = position.X.Offset * scale - findJumpShift(scale)

	return UDim2.new(1, x, 1, position.Y.Offset * scale)
end

-- Da borda direita da tela até o lado esquerdo do botão, para quem precisa caber antes dele
function TouchButtonLayout.getReach(name: string): number
	local size = TouchButtonConfig.Buttons[name].Size

	return size * ScreenScaleModule.getTouchScale(size) - computePosition(name).X.Offset
end

-- A posição vem do nome do botão. Reaplica quando a tela ou a entrada mudam
function TouchButtonLayout.observe(button: GuiObject): RBXScriptConnection
	-- Cresce a partir da âncora, o canto inferior direito
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = button

	return ScreenScaleModule.observe(function()
		local size = TouchButtonConfig.Buttons[button.Name].Size
		uiScale.Scale = ScreenScaleModule.getTouchScale(size)
		button.Position = computePosition(button.Name)
	end)
end

return table.freeze(TouchButtonLayout)
