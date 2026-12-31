--!strict
-- A corrida pelo analógico: diz se ele está empurrado até o fim. É o único lugar que lê o curso,
-- na MoveAction dos PlayerScripts do Roblox, porque o Humanoid.MoveDirection vem sempre
-- normalizado. É uma estrutura interna do Roblox: se ela mudar, o toque fica sem corrida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)

local ACTION_PATH = { "PlayerModule", "InputContexts", "CharacterContext", "MoveAction" }
local WAIT_TIMEOUT = 10 -- por nível do caminho, em segundos

local moveAction: InputAction? = nil
local isEngaged = false
local needsRelease = false

local function findMoveAction()
	local current: Instance = StarterPlayer
	for _, name in ACTION_PATH do
		local child = current:WaitForChild(name, WAIT_TIMEOUT)
		if not child then
			break
		end
		current = child
	end

	if current:IsA("InputAction") then
		moveAction = current
		return
	end
	warn(`SprintStick: {table.concat(ACTION_PATH, ".")} não existe; sem corrida pelo analógico`)
end

-- Sem segurar quem carrega o módulo
task.spawn(findMoveAction)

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
