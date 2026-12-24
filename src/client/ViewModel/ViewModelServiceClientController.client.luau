--!strict
-- Entrada da visão em 1ª pessoa: mostra o item que está na mão e aplica os balanços.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CameraSway = require(script.Parent.Parent.Camera.CameraSway)
local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHands = require(script.Parent.ViewModelHands)

local RENDER_STEP_NAME = "ViewModel"
-- Fora do R6 os braços não existem, e a espera não pode travar o item nem a câmera
local ARM_WAIT_TIMEOUT = 5

-- O que só existe enquanto o personagem está vivo
type Life = {
	tracker: MovementTracker.MovementTracker,
	cameraSway: CameraSway.CameraSway,
	connections: { RBXScriptConnection },
}

local player = Players.LocalPlayer

local currentLife: Life? = nil

local function endLife()
	ViewModelHands.clear()

	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	for _, connection in life.connections do
		connection:Disconnect()
	end
	life.tracker:Destroy()
	life.cameraSway:Destroy()
end

local function findHeldItem(character: Model): (ViewModelConfig.Item, Instance?)
	for _, item in ViewModelConfig.Items do
		local tool = if item.ToolName then character:FindFirstChild(item.ToolName) else nil
		if tool then
			return item, tool
		end
	end

	return ViewModelConfig.DefaultItem, nil
end

-- Só na tela do dono: os outros jogadores continuam vendo a Tool
local function hideTool(tool: Instance)
	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = 1
		end
	end
end

local function refreshItem(character: Model)
	local item, tool = findHeldItem(character)
	if tool then
		hideTool(tool)
	end
	ViewModelHands.show(item, character)
end

local function watchItem(character: Model): { RBXScriptConnection }
	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			refreshItem(character)
		end
	end

	return {
		character.ChildAdded:Connect(onChildChanged),
		character.ChildRemoved:Connect(onChildChanged),
	}
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	for _, arm in ViewModelConfig.DefaultItem.Arms do
		character:WaitForChild(arm.Limb, ARM_WAIT_TIMEOUT)
	end
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	local connections = watchItem(character)
	table.insert(connections, humanoid.Died:Connect(endLife))
	currentLife = {
		tracker = MovementTracker.new(humanoid, rootPart),
		cameraSway = CameraSway.new(humanoid),
		connections = connections,
	}
	refreshItem(character)
end

local function update(deltaTime: number)
	local life = currentLife
	if not life then
		return
	end

	local motion = life.tracker:update(deltaTime)
	ViewModelHands.update(deltaTime, motion)
	life.cameraSway:update(deltaTime, motion)
end

-- Depois da câmera e do tiro, para o item usar a visão e o recuo do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 2, update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
