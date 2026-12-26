--!strict
-- Entrada da colocação no client: toque ou clique com o bloco na mão e fantasma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local BlockGhost = require(script.Parent.BlockGhost)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementServiceClient = require(script.Parent.BlockPlacementServiceClient)
local BlockTargeting = require(script.Parent.BlockTargeting)
local PlaceSmoke = require(script.Parent.PlaceSmoke)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local player = Players.LocalPlayer
local ghost = BlockGhost.new()

-- Cópia do estoque do server, para não mostrar o fantasma sem blocos
local blockCount = 0
local nextPlaceTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: { RBXScriptConnection } } = {}
local holdConnection: RBXScriptConnection? = nil
-- Alvo calculado uma vez por frame para o fantasma e reaproveitado na colocação
local targetCell: Vector3? = nil
local targetPoint: Vector3? = nil

local function findTarget(character: Model): (Vector3?, Vector3?)
	local isLimitReached = workspace:GetAttribute(BlockPlacementConfig.LimitReachedAttribute)
	if blockCount <= 0 or isLimitReached then
		return nil, nil
	end

	return BlockTargeting.findCell(character)
end

local function place()
	-- Segurando, a corrida fica interrompida mesmo sem um alvo válido
	if blockCount > 0 then
		SprintState.interrupt()
	end

	local now = os.clock()
	if now < nextPlaceTime or now < drawEndTime then
		return
	end

	local cell, point = targetCell, targetPoint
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
local function startPlacing()
	stopPlacing()
	if SettingsMenuState.isOpen() then
		return
	end

	place()
	holdConnection = RunService.Heartbeat:Connect(place)
end

local function watchTool(character: Model, child: Instance)
	local isBlockTool = child:IsA("Tool") and child.Name == BlockPlacementConfig.ToolName
	if not isBlockTool or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + BlockPlacementConfig.DrawDuration
	ghost:start(function()
		targetCell, targetPoint = findTarget(character)
		return targetCell
	end)
	local tool = child :: Tool
	toolConnections[child] = {
		tool.Activated:Connect(startPlacing),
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
	targetCell, targetPoint = nil, nil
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

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	table.insert(
		characterConnections,
		humanoid.Died:Connect(function()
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

BlockPlacementServiceClient.onCountChanged(function(count)
	blockCount = count
	ViewModelHands.setEmpty(BlockPlacementConfig.ToolName, count <= 0)
end)

BlockPlacementServiceClient.onBlockPlaced(PlaceSmoke.play)

-- Fora da janela, o soltar do clique não chega
UserInputService.WindowFocusReleased:Connect(stopPlacing)
SettingsMenuState.onOpened(stopPlacing)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
