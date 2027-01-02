--!strict
-- A corrida pelo analógico: diz se o dedo o esticou bastante. O curso do analógico do Roblox chega
-- ao máximo com poucos pixels, então aqui se mede a distância do dedo até onde ele começou, pela
-- ThumbstickAction dos PlayerScripts. É uma estrutura interna do Roblox: se ela mudar, o toque fica
-- sem corrida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

local ACTION_PATH = { "PlayerModule", "InputContexts", "TransformerContext", "ThumbstickAction" }
local WARN_DELAY = 10 -- em segundos

local thumbstickAction: InputAction? = nil
-- Onde o dedo encostou; nil sem dedo no analógico
local startPosition: Vector2? = nil
local isEngaged = false
local needsRelease = false

-- Fora do analógico os PlayerScripts informam (-1, -1), e antes do primeiro toque, zero
local function isActive(position: Vector2): boolean
	return position.X > 0 and position.Y > 0
end

local function onStateChanged(position: Vector2)
	if not isActive(position) then
		startPosition = nil
	elseif not startPosition then
		startPosition = position
	end
end

local function watchThumbstick()
	local current: Instance = StarterPlayer
	for _, name in ACTION_PATH do
		-- Sem desistir: se os PlayerScripts demorarem, a corrida passa a valer quando chegarem
		current = current:WaitForChild(name)
	end

	-- De outro tipo, o GetState não devolveria um Vector2
	if current:IsA("InputAction") and current.Type == Enum.InputActionType.ViewportPosition then
		thumbstickAction = current
		current.StateChanged:Connect(onStateChanged)
	end
end

-- Sem segurar quem carrega o módulo
task.spawn(watchThumbstick)

task.delay(WARN_DELAY, function()
	if not thumbstickAction then
		local path = table.concat(ACTION_PATH, ".")
		warn(`SprintStick: {path} (ViewportPosition) não encontrada; sem corrida pelo analógico`)
	end
end)

-- Quanto o dedo andou desde que encostou, em pixels no celular
local function readDistance(): number
	local action = thumbstickAction
	local start = startPosition
	if not action or not start or UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
		return 0
	end

	local position = action:GetState() :: Vector2
	if not isActive(position) then
		return 0
	end

	-- Em tela grande o analógico do Roblox tem o dobro do tamanho
	local scale = if ScreenScaleModule.isPhone()
		then 1
		else TouchButtonConfig.SprintStickTabletScale

	return (position - start).Magnitude / scale
end

local SprintStick = {}

-- Liga numa distância e desliga numa menor, para a corrida não piscar no limite
function SprintStick.isPushed(): boolean
	local distance = readDistance()
	if distance < TouchButtonConfig.SprintStickRelease then
		isEngaged = false
		needsRelease = false
	elseif distance >= TouchButtonConfig.SprintStickStart and not needsRelease then
		isEngaged = true
	end

	return isEngaged
end

-- Só volta a valer depois de o analógico recuar
function SprintStick.requireRelease()
	isEngaged = false
	needsRelease = true
end

return table.freeze(SprintStick)
