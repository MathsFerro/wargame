--!strict
-- Entrada da construção no client: toque ou clique com o martelo na mão, menu e fantasma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BlockGhost = require(script.Parent.BlockGhost)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementServiceClient = require(script.Parent.BlockPlacementServiceClient)
local BlockTargeting = require(script.Parent.BlockTargeting)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionMenu = require(script.Parent.Parent.Construction.ConstructionMenu)
local ConstructionSelection = require(script.Parent.Parent.Construction.ConstructionSelection)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local Notification = require(script.Parent.Parent.Notification.Notification)
local PlaceSmoke = require(script.Parent.PlaceSmoke)
local PromptState = require(script.Parent.Parent.Input.PromptState)
local SiteHammer = require(script.Parent.Parent.ConstructionSite.SiteHammer)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WorldTouchHold = require(script.Parent.Parent.Input.WorldTouchHold)

local player = Players.LocalPlayer
local ghost = BlockGhost.new()

-- Cópia do estoque do server, para o fantasma vermelho e para não enviar pedidos sem terra
local blockCount = 0
local nextPlaceTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: { RBXScriptConnection } } = {}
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

-- O server recusa tudo com o teto de construções cheio ou com obras demais do jogador
local function isLimitReached(): boolean
	return workspace:GetAttribute(BlockPlacementConfig.LimitReachedAttribute) == true
		or ConstructionSiteModule.countOwned(player.UserId)
			>= ConstructionSiteConfig.MaxPerPlayer
end

local function canStrike(): boolean
	return not ActionLock.isLocked() and os.clock() >= drawEndTime and not LadderState.isClimbing()
end

local function findPlacement(character: Model): BlockGhost.Placement?
	-- Batendo em uma obra, não há fantasma nem outra peça a posicionar
	if SiteHammer.update(character, canStrike()) then
		target = nil
		return nil
	end

	local construction = ConstructionSelection.get()
	local held = if target then target.snap else nil
	target = BlockTargeting.find(character, construction, held)
	if not target then
		return nil
	end

	return {
		construction = construction,
		cframe = target.cframe,
		isValid = target.isValid and canAfford() and not isLimitReached(),
	}
end

local function refreshMenu()
	menu:show(ConstructionSelection.get(), canAfford())
	menu:setVisible(next(toolConnections) ~= nil and not ActionLock.isLocked())
end

local function place()
	if SiteHammer.isHammering() then
		return
	end
	if not canAfford() then
		warnIfMissingDirt()
		return
	end
	-- A tentativa já interrompe a corrida, mesmo sem um lugar válido
	SprintState.interrupt()

	local now = os.clock()
	if now < nextPlaceTime or now < drawEndTime then
		return
	end

	local current = target
	if current and current.isValid and not isLimitReached() then
		nextPlaceTime = now + BlockPlacementConfig.PlaceInterval
		BlockPlacementServiceClient.place(
			ConstructionSelection.get().Id,
			current.point,
			current.yaw,
			current.snap
		)
		SiteHammer.notePlacement()
		ViewModelHands.swing()
	end
end

-- Uma peça por toque: segurar não repete
local function onActivated()
	if ActionLock.isLocked() then
		return
	end

	-- Enquanto o botão não solta, a corrida pelo analógico espera
	SprintState.setActionHeld("Hammer", true)
	place()
end

local function stopHolding()
	SprintState.setActionHeld("Hammer", false)
end

local function stopTouchHolding()
	SprintState.setActionHeld("HammerTouch", false)
end

-- No toque, o dedo segurado não passa pela Tool. Não coloca peça, só segura a corrida
WorldTouchHold.new(function()
	if next(toolConnections) ~= nil then
		SprintState.setActionHeld("HammerTouch", true)
	end
end, stopTouchHolding)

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
		tool.Activated:Connect(onActivated),
		tool.Deactivated:Connect(stopHolding),
	}
	refreshMenu()
	warnIfMissingDirt()
end

local function unwatchTool(child: Instance)
	local connections = toolConnections[child]
	if not connections then
		return
	end

	stopHolding()
	stopTouchHolding()
	for _, connection in connections do
		connection:Disconnect()
	end
	toolConnections[child] = nil
	ghost:stop()
	SiteHammer.stop()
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
			-- Sem isso, o fantasma continua por trás da tela de loadout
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
UserInputService.WindowFocusReleased:Connect(stopHolding)

ActionLock.onLocked(function()
	stopHolding()
	notification:hide()
end)
ActionLock.onChanged(refreshMenu)

ConstructionSelection.onChanged(function()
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
LocalDeath.observe(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
