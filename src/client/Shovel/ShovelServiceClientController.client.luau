--!strict
-- Entrada da pá no client: todo toque golpeia, e só o bloco no centro da tela é enviado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelServiceClient = require(script.Parent.ShovelServiceClient)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local player = Players.LocalPlayer

-- RespectCanCollide atravessa acessórios, como o raio do server
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local nextSwingTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: RBXScriptConnection } = {}

local function findTargetBlock(character: Model): (BasePart?, Vector3?)
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	if not camera or not head or not head:IsA("BasePart") then
		return nil, nil
	end

	local viewportCenter = camera.ViewportSize / 2
	local ray = camera:ViewportPointToRay(viewportCenter.X, viewportCenter.Y)
	-- O raio sai da câmera, mas o alcance é contado da cabeça
	local length = (ray.Origin - head.Position).Magnitude + ShovelConfig.Range

	raycastParams.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * length, raycastParams)
	if not result or not result.Instance:HasTag(BlockConfig.Tag) then
		return nil, nil
	end

	if (result.Position - head.Position).Magnitude > ShovelConfig.Range then
		return nil, nil
	end

	return result.Instance, result.Position
end

local function swing(character: Model)
	local now = os.clock()
	if now < nextSwingTime or now < drawEndTime then
		return
	end

	nextSwingTime = now + ShovelConfig.SwingInterval
	ViewModelHands.swing()

	local block, point = findTargetBlock(character)
	if block and point then
		ShovelServiceClient.hit(block, point)
	end
end

local function watchTool(character: Model, child: Instance)
	if not child:IsA("Tool") or child.Name ~= ShovelConfig.ToolName or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + ShovelConfig.DrawDuration
	toolConnections[child] = child.Activated:Connect(function()
		swing(character)
	end)
end

local function unwatchTool(child: Instance)
	local connection = toolConnections[child]
	if not connection then
		return
	end

	connection:Disconnect()
	toolConnections[child] = nil
end

local function stopWatchingCharacter()
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)

	for tool in toolConnections do
		unwatchTool(tool)
	end
end

local function watchCharacter(character: Model)
	stopWatchingCharacter()

	table.insert(
		characterConnections,
		character.ChildAdded:Connect(function(child)
			watchTool(character, child)
		end)
	)
	table.insert(characterConnections, character.ChildRemoved:Connect(unwatchTool))

	for _, child in character:GetChildren() do
		watchTool(character, child)
	end
end

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
