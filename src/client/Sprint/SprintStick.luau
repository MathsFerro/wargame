--!strict
-- A corrida pelo analógico: diz se ele está empurrado até o fim. É o único lugar que lê o curso,
-- na MoveAction dos PlayerScripts do Roblox, porque o Humanoid.MoveDirection vem sempre
-- normalizado. É uma estrutura interna do Roblox: se ela mudar, o toque fica sem corrida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

local ACTION_PATH = { "PlayerModule", "InputContexts", "CharacterContext", "MoveAction" }
local WARN_DELAY = 10 -- em segundos

local moveAction: InputAction? = nil
local isEngaged = false
local needsRelease = false

local function findMoveAction()
	local current: Instance = StarterPlayer
	for _, name in ACTION_PATH do
		-- Sem desistir: se os PlayerScripts demorarem, a corrida passa a valer quando chegarem
		current = current:WaitForChild(name)
	end

	-- De outro tipo, o GetState não devolveria um Vector2
	if current:IsA("InputAction") and current.Type == Enum.InputActionType.Direction2D then
		moveAction = current
	end
end

-- Sem segurar quem carrega o módulo
task.spawn(findMoveAction)

task.delay(WARN_DELAY, function()
	if not moveAction then
		local path = table.concat(ACTION_PATH, ".")
		warn(`SprintStick: {path} (Direction2D) não encontrada; sem corrida pelo analógico`)
	end
end)

local function readDeflection(): number
	if not moveAction or UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
		return 0
	end

	return (moveAction:GetState() :: Vector2).Magnitude
end

local SprintStick = {}

-- Liga num curso e desliga num menor, para a corrida não piscar no limite
function SprintStick.isPushed(): boolean
	local deflection = readDeflection()
	if deflection < TouchButtonConfig.SprintStickRelease then
		isEngaged = false
		needsRelease = false
	elseif deflection >= TouchButtonConfig.SprintStickStart and not needsRelease then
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
