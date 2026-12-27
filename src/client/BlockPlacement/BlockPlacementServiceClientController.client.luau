--!strict
-- Entrada da construção no client: toque ou clique com o martelo na mão, menu e fantasma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BlockGhost = require(script.Parent.BlockGhost)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementServiceClient = require(script.Parent.BlockPlacementServiceClient)
local BlockTargeting = require(script.Parent.BlockTargeting)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionMenu = require(script.Parent.Parent.Construction.ConstructionMenu)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local ConstructionSelection = require(script.Parent.Parent.Construction.ConstructionSelection)
local Notification = require(script.Parent.Parent.Notification.Notification)
local PlaceSmoke = require(script.Parent.PlaceSmoke)
local PromptState = require(script.Parent.Parent.Input.PromptState)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local player = Players.LocalPlayer
local ghost = BlockGhost.new()

-- Cópia do estoque do server, para o fantasma vermelho e para não enviar pedidos sem terra
local blockCount = 0
local nextPlaceTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: { RBXScriptConnection } } = {}
local holdConnection: RBXScriptConnection? = nil
-- Alvo calculado uma vez por frame para o fantasma e reaproveitado na colocação
local target: BlockTargeting.Target? = nil
local menu = ConstructionMenu.new(player:WaitForChild("PlayerGui"), ConstructionSelection.step)

local notification = Notification.getShared(player:WaitForChild("PlayerGui"))

local function canAfford(): boolean
	return blockCount >= ConstructionSelection.get().Cost
end

-- Só com o martelo na mão e sem tela ou menu por cima
local function warnIfMissingDirt()
	if next(toolConnections) == nil or ActionLock.isLocked() or canAfford() then
		return
	end

	notification:show(BlockPlacementConfig.MissingDirtMessage)
end

local function findPlacement(character: Model): BlockGhost.Placement?
	local construction = ConstructionSelection.get()
	local isLimitReached = workspace:GetAttribute(BlockPlacementConfig.LimitReachedAttribute)
	target = if not isLimitReached then BlockTargeting.find(character, construction) else nil
	if not target then
		return nil
	end

	return {
		construction = construction,
		cframe = ConstructionModule.getCFrame(construction, target.cell, target.facing),
		isAffordable = canAfford(),
	}
end

local function refreshMenu()
	menu:show(ConstructionSelection.get(), canAfford())
	menu:setVisible(next(toolConnections) ~= nil and not ActionLock.isLocked())
end

local function place()
	if not canAfford() then
		warnIfMissingDirt()
		return
	end
	-- Segurando, a corrida fica interrompida mesmo sem um alvo válido
	SprintState.interrupt()

	local now = os.clock()
	if now < nextPlaceTime or now < drawEndTime then
		return
	end

	local current = target
	if current then
		nextPlaceTime = now + BlockPlacementConfig.PlaceInterval
		BlockPlacementServiceClient.place(
			ConstructionSelection.get().Id,
			current.cell,
			current.point,
			current.facing
		)
		ViewModelHands.swing()
	end
end

local function stopPlacing()
	if holdConnection then
		holdConnection:Disconnect()
		holdConnection = nil
	end
end

-- Segurando, o bloco se repete a cada intervalo; as construções são uma por toque
local function startPlacing()
	stopPlacing()
	if ActionLock.isLocked() then
		return
	end

	place()
	if ConstructionSelection.get().RepeatsOnHold then
		holdConnection = RunService.Heartbeat:Connect(place)
	end
end

local function watchTool(character: Model, child: Instance)
	local isBlockTool = child:IsA("Tool") and child.Name == BlockPlacementConfig.ToolName
	if not isBlockTool or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + BlockPlacementConfig.DrawDuration
	ghost:start(function()
		return findPlacement(character)
	end)
	local tool = child :: Tool
	toolConnections[child] = {
		tool.Activated:Connect(startPlacing),
		tool.Deactivated:Connect(stopPlacing),
	}
	refreshMenu()
	warnIfMissingDirt()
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
	target = nil
	notification:hide()
	refreshMenu()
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
	local couldAfford = canAfford()
	blockCount = count
	refreshMenu()
	if canAfford() then
		notification:hide()
	elseif couldAfford then
		warnIfMissingDirt()
	end
end)

BlockPlacementServiceClient.onBlockPlaced(PlaceSmoke.play)

-- Fora da janela, o soltar do clique não chega
UserInputService.WindowFocusReleased:Connect(stopPlacing)
ActionLock.onLocked(function()
	stopPlacing()
	notification:hide()
end)
ActionLock.onChanged(refreshMenu)

ConstructionSelection.onChanged(function()
	-- Trocar segurando o clique não repete a construção nova
	stopPlacing()
	target = nil
	notification:hide()
	refreshMenu()
	warnIfMissingDirt()
end)
TouchInput.observe(function(isTouch)
	menu:setStyle(isTouch)
end)
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed or not menu:isVisible() then
		return
	end
	-- Com um prompt na tela, a tecla é dele, já no primeiro aperto
	if PromptState.isKeyTaken(input.KeyCode) then
		return
	end

	if input.KeyCode == ConstructionConfig.Menu.PreviousKey then
		ConstructionSelection.step(-1)
	elseif input.KeyCode == ConstructionConfig.Menu.NextKey then
		ConstructionSelection.step(1)
	end
end)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
