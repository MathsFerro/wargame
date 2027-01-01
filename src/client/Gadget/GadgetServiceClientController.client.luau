--!strict
-- Entrada dos gadgets no client: toque ou clique com o gadget na mão, e o item sumido na recarga.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local GadgetServiceClient = require(script.Parent.GadgetServiceClient)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local player = Players.LocalPlayer

local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: RBXScriptConnection } = {}

local function use(gadgetId: string)
	local camera = workspace.CurrentCamera
	local isBlocked = ActionLock.isLocked() or LadderState.isClimbing()
	if not camera or isBlocked or os.clock() < drawEndTime then
		return
	end

	if GadgetServiceClient.getCooldown(gadgetId) then
		return
	end

	SprintState.interrupt()
	GadgetServiceClient.use(camera.CFrame.LookVector)
end

local function watchTool(child: Instance)
	local gadget = GadgetConfig.Gadgets[child.Name]
	-- Sem recarga não há uso por toque (no toque, o Activated dispara em qualquer lugar da tela)
	if not child:IsA("Tool") or not gadget or not gadget.Cooldown or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + GadgetConfig.DrawDuration
	toolConnections[child] = child.Activated:Connect(function()
		use(child.Name)
	end)
end

local function unwatchTool(child: Instance)
	local connection = toolConnections[child]
	if connection then
		connection:Disconnect()
		toolConnections[child] = nil
	end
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

	table.insert(characterConnections, character.ChildAdded:Connect(watchTool))
	table.insert(characterConnections, character.ChildRemoved:Connect(unwatchTool))

	for _, child in character:GetChildren() do
		watchTool(child)
	end
end

GadgetServiceClient.onCooldownChanged(function(gadgetId, cooldown)
	ViewModelHands.setEmpty(gadgetId, cooldown ~= nil)
end)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
