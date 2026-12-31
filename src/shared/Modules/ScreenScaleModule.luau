--!strict
-- Fator de escala único do HUD, pelo tamanho da tela. Só no client, que tem a câmera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ScreenScaleConfig = require(ReplicatedStorage.Shared.ScreenScaleConfig)

local ScreenScaleModule = {}

local cachedViewportSize: Vector2? = nil
local cachedInput: Enum.PreferredInput? = nil
local cachedScale = 1
local changed: BindableEvent? = nil

local function getCamera(): Camera
	while not workspace.CurrentCamera do
		workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	end

	return workspace.CurrentCamera :: Camera
end

function ScreenScaleModule.isPhone(): boolean
	local size = getCamera().ViewportSize

	return math.min(size.X, size.Y) <= ScreenScaleConfig.PhoneMaxAxis
end

-- Menor que 1 só no celular por toque. No resto, nunca: em janela pequena, os alvos e o texto não
-- podem encolher
local function computeScale(viewportSize: Vector2, input: Enum.PreferredInput): number
	if input == Enum.PreferredInput.Touch and ScreenScaleModule.isPhone() then
		local ratio = viewportSize.Y / ScreenScaleConfig.PhoneReferenceHeight
		return math.clamp(ratio, ScreenScaleConfig.PhoneMinScale, 1)
	end

	local ratio = viewportSize / ScreenScaleConfig.ReferenceSize

	return math.max(1, math.min(ratio.X, ratio.Y))
end

-- Recalcula só quando a tela ou a entrada mudam. Conferido na leitura, e não em um evento
-- próprio, para quem lê dentro de um aviso de mudança nunca receber o valor anterior
function ScreenScaleModule.getScale(): number
	local viewportSize = getCamera().ViewportSize
	local input = UserInputService.PreferredInput
	if viewportSize ~= cachedViewportSize or input ~= cachedInput then
		cachedViewportSize = viewportSize
		cachedInput = input
		cachedScale = computeScale(viewportSize, input)
	end

	return cachedScale
end

-- O fator de um alvo de toque com este lado, que não encolhe além do mínimo
function ScreenScaleModule.getTouchScale(targetSize: number): number
	return math.max(ScreenScaleModule.getScale(), ScreenScaleConfig.MinTouchSize / targetSize)
end

-- Para quem tem escala própria: vale a maior, menos quando o celular pede para encolher
function ScreenScaleModule.combine(ownScale: number): number
	local scale = ScreenScaleModule.getScale()

	return if scale < 1 then scale else math.max(ownScale, scale)
end

local function getChangedSignal(): RBXScriptSignal
	local camera = getCamera()
	if changed then
		return changed.Event
	end

	local event = Instance.new("BindableEvent")
	local function notify()
		event:Fire()
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(notify)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(notify)
	changed = event

	return event.Event
end

-- Chama na hora e a cada mudança de tela ou de entrada. Quem chama desfaz a conexão
function ScreenScaleModule.observe(listener: () -> ()): RBXScriptConnection
	local connection = getChangedSignal():Connect(listener)
	listener()

	return connection
end

-- Contêiner com um fator próprio, relido a cada mudança de tela ou de entrada: os Offsets dos
-- filhos crescem com ele, e as posições em Scale continuam valendo para a tela inteira. A conexão
-- acaba junto com o contêiner
function ScreenScaleModule.createScaledRoot(parent: Instance, getFactor: () -> number): Frame
	local root = Instance.new("Frame")
	root.Name = "ScaleRoot"
	root.BackgroundTransparency = 1

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = root
	root.Parent = parent

	local connection = ScreenScaleModule.observe(function()
		local scale = getFactor()
		uiScale.Scale = scale
		root.Size = UDim2.fromScale(1 / scale, 1 / scale)
	end)
	root.Destroying:Once(function()
		connection:Disconnect()
	end)

	return root
end

-- Contêiner do HUD de uma tela, no fator do HUD. Com botões dentro, smallestTarget é o lado do
-- menor deles
function ScreenScaleModule.createRoot(parent: Instance, smallestTarget: number?): Frame
	return ScreenScaleModule.createScaledRoot(parent, function()
		return if smallestTarget
			then ScreenScaleModule.getTouchScale(smallestTarget)
			else ScreenScaleModule.getScale()
	end)
end

return table.freeze(ScreenScaleModule)
