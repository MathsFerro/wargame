--!strict
-- Entrada da colocação no client: toque ou clique com o bloco na mão, fantasma e contador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockCounterHud = require(script.Parent.BlockCounterHud)
local BlockGhost = require(script.Parent.BlockGhost)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementServiceClient = require(script.Parent.BlockPlacementServiceClient)
local BlockTargeting = require(script.Parent.BlockTargeting)
local PlaceSmoke = require(script.Parent.PlaceSmoke)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local player = Players.LocalPlayer
local hud = BlockCounterHud.new(player:WaitForChild("PlayerGui"))
local ghost = BlockGhost.new()

-- Cópia do estoque do server, para o contador e para não mostrar o fantasma sem blocos
local blockCount = 0
local nextPlaceTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: { RBXScriptConnection } } = {}
local holdConnection: RBXScriptConnection? = nil

local function findTarget(character: Model): (Vector3?, Vector3?)
	if blockCount <= 0 then
		return nil, nil
	end

	local cell, point, refusal = BlockTargeting.findCell(character)
	if RunService:IsStudio() then
		hud:setHint(refusal or "")
	end

	return cell, point
end

local function place(character: Model)
	local now = os.clock()
	if now < nextPlaceTime or now < drawEndTime then
		return
	end

	local cell, point = findTarget(character)
	if cell and point then
		nextPlaceTime = now + BlockPlacementConfig.PlaceInterval
		BlockPlacementServiceClient.place(cell, point)
		ViewModelHands.swing()
	end
end

local function stopPlacing()
	if holdConnection then
		holdConnection:Disconnect()
		holdConnection = nil
	end
end

-- Segurando, coloca um bloco a cada intervalo onde o fantasma estiver
local function startPlacing(character: Model)
	stopPlacing()
	place(character)
	holdConnection = RunService.Heartbeat:Connect(function()
		place(character)
	end)
end

local function watchTool(character: Model, child: Instance)
	local isBlockTool = child:IsA("Tool") and child.Name == BlockPlacementConfig.ToolName
	if not isBlockTool or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + BlockPlacementConfig.DrawDuration
	ghost:start(function()
		return (findTarget(character))
	end)
	local tool = child :: Tool
	toolConnections[child] = {
		tool.Activated:Connect(function()
			startPlacing(character)
		end),
		tool.Deactivated:Connect(stopPlacing),
	}
end

local function unwatchTool(child: Instance)
	local connections = toolConnections[child]
	if not connections then
		return
	end

	stopPlacing()
	for _, connection in connections do
		connection:Disconnect()
	end
	toolConnections[child] = nil
	ghost:stop()
end

local function stopWatchingCharacter()
	hud:setVisible(false)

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

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	hud:setVisible(true)
	table.insert(
		characterConnections,
		humanoid.Died:Connect(function()
			hud:setVisible(false)
			-- Sem isso, o clique segurado na morte continua por trás da tela de loadout
			for tool in toolConnections do
				unwatchTool(tool)
			end
		end)
	)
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

BlockPlacementServiceClient.onCountChanged(function(count, limit)
	blockCount = count
	hud:setCount(count, limit)
	ViewModelHands.setEmpty(BlockPlacementConfig.ToolName, count <= 0)
end)

BlockPlacementServiceClient.onBlockPlaced(PlaceSmoke.play)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
