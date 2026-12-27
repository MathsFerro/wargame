--!strict
-- Entrada da pá no client: todo toque golpeia, e só o que está no centro da tela é enviado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local DirtPileModule = require(ReplicatedStorage.Shared.Modules.DirtPileModule)
local DirtPileReaction = require(script.Parent.Parent.DirtPile.DirtPileReaction)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelServiceClient = require(script.Parent.ShovelServiceClient)
local ShovelTargetHighlight = require(script.Parent.ShovelTargetHighlight)
local ShovelTargeting = require(script.Parent.ShovelTargeting)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)

local player = Players.LocalPlayer
local targetHighlight = ShovelTargetHighlight.new()

local nextSwingTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: RBXScriptConnection } = {}

local function swing(character: Model)
	local now = os.clock()
	if ActionLock.isLocked() or now < nextSwingTime or now < drawEndTime then
		return
	end

	nextSwingTime = now + ShovelConfig.SwingInterval
	ViewModelHands.swing()
	WeaponSounds.playSwing(character)
	SprintState.interrupt()

	local part, point = ShovelTargeting.findTarget(character)
	if not part or not point then
		return
	end

	ShovelServiceClient.hit(part, point)

	-- Na hora, sem esperar o server
	local pile = DirtPileModule.findPile(part)
	if pile and DirtPileModule.isTeamPile(player, pile) then
		DirtPileReaction.play(pile)
	end
end

local function watchTool(character: Model, child: Instance)
	if not child:IsA("Tool") or child.Name ~= ShovelConfig.ToolName or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + ShovelConfig.DrawDuration
	-- A ativação replica para o server, que toca o golpe para os outros: com o menu aberto a
	-- Tool fica desativada, e não só o golpe deste client
	local tool = child :: Tool
	tool.Enabled = not ActionLock.isLocked()
	targetHighlight:start(character)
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
	targetHighlight:stop()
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

ActionLock.onChanged(function(isLocked)
	for tool in toolConnections do
		(tool :: Tool).Enabled = not isLocked
	end
end)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
