--!strict
-- Fator de escala único do HUD, pelo tamanho da tela. Só no client, que tem a câmera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScreenScaleConfig = require(ReplicatedStorage.Shared.ScreenScaleConfig)

local ScreenScaleModule = {}

local cachedViewportSize: Vector2? = nil
local cachedScale = 1

local function getCamera(): Camera
	while not workspace.CurrentCamera do
		workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	end

	return workspace.CurrentCamera :: Camera
end

-- Nunca menor que 1: em tela pequena, os alvos de toque e o texto não podem encolher
local function computeScale(viewportSize: Vector2): number
	local ratio = viewportSize / ScreenScaleConfig.ReferenceSize

	return math.max(1, math.min(ratio.X, ratio.Y))
end

-- Recalcula só quando o tamanho muda. Conferido na leitura, e não em um evento próprio, para quem
-- lê dentro de um aviso de mudança nunca receber o valor anterior
function ScreenScaleModule.getScale(): number
	local viewportSize = getCamera().ViewportSize
	if viewportSize ~= cachedViewportSize then
		cachedViewportSize = viewportSize
		cachedScale = computeScale(viewportSize)
	end

	return cachedScale
end

-- Chama na hora e a cada mudança de tamanho da tela. Quem chama desfaz a conexão
function ScreenScaleModule.observe(listener: () -> ()): RBXScriptConnection
	local connection = getCamera():GetPropertyChangedSignal("ViewportSize"):Connect(listener)
	listener()

	return connection
end

-- Contêiner do HUD de uma tela: os Offsets dos filhos crescem com a escala, e as posições em
-- Scale continuam valendo para a tela inteira. A conexão acaba junto com o contêiner
function ScreenScaleModule.createRoot(parent: Instance): Frame
	local root = Instance.new("Frame")
	root.Name = "ScaleRoot"
	root.BackgroundTransparency = 1

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = root
	root.Parent = parent

	local connection = ScreenScaleModule.observe(function()
		local scale = ScreenScaleModule.getScale()
		uiScale.Scale = scale
		root.Size = UDim2.fromScale(1 / scale, 1 / scale)
	end)
	root.Destroying:Once(function()
		connection:Disconnect()
	end)

	return root
end

return table.freeze(ScreenScaleModule)
