--!strict
-- Entrada da pá no client: tocar golpeia e segurar repete. Só o que está no centro da tela é enviado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local DirtBoxModule = require(ReplicatedStorage.Shared.Modules.DirtBoxModule)
local DirtBoxReaction = require(script.Parent.Parent.DirtBox.DirtBoxReaction)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelServiceClient = require(script.Parent.ShovelServiceClient)
local ShovelTargetHighlight = require(script.Parent.ShovelTargetHighlight)
local ShovelTargeting = require(script.Parent.ShovelTargeting)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)
local WorldTouchHold = require(script.Parent.Parent.Input.WorldTouchHold)

local player = Players.LocalPlayer
local targetHighlight = ShovelTargetHighlight.new()

local nextSwingTime = 0
local drawEndTime = 0
local characterConnections: { RBXScriptConnection } = {}
local toolConnections: { [Instance]: { RBXScriptConnection } } = {}
local holdConnection: RBXScriptConnection? = nil

-- Com um menu aberto ou em uma escada
local function isBlocked(): boolean
	return ActionLock.isLocked() or LadderState.isClimbing()
end

-- Balança a Caixa de Terra do próprio time
local function playDigReaction(part: BasePart)
	local box = DirtBoxModule.findTeamBox(player, part)
	if box then
		DirtBoxReaction.play(box)
	end
end

local function swing(character: Model)
	local now = os.clock()
	if isBlocked() or now < nextSwingTime or now < drawEndTime then
		return
	end

	nextSwingTime = now + ShovelConfig.SwingInterval
	ShovelServiceClient.swing()
	ViewModelHands.swing()
	WeaponSounds.playSwing(character)
	SprintState.interrupt()

	local part, point = ShovelTargeting.findTarget(character)
	if not part or not point then
		return
	end

	ShovelServiceClient.hit(part, point)

	-- Na hora, sem esperar o server
	playDigReaction(part)
end

local function stopDigging()
	SprintState.setActionHeld("Shovel", false)
	if holdConnection then
		holdConnection:Disconnect()
		holdConnection = nil
	end
end

-- Segurando, o golpe se repete na cadência da pá
local function startDigging(character: Model)
	stopDigging()
	-- O dedo segurado na escada não vira golpe ao sair dela
	if isBlocked() then
		return
	end
	SprintState.setActionHeld("Shovel", true)
	swing(character)
	holdConnection = RunService.Heartbeat:Connect(function()
		swing(character)
	end)
end

-- No toque, segurar não passa pela Tool
local touchHold = WorldTouchHold.new(function()
	local character = player.Character
	if character and next(toolConnections) ~= nil then
		startDigging(character)
	end
end, stopDigging)

local function watchTool(character: Model, child: Instance)
	if not child:IsA("Tool") or child.Name ~= ShovelConfig.ToolName or toolConnections[child] then
		return
	end

	drawEndTime = os.clock() + ShovelConfig.DrawDuration
	-- A ativação replica para o server, que toca o golpe para os outros: bloqueada, a Tool fica
	-- desativada, e não só o golpe deste client
	local tool = child :: Tool
	tool.Enabled = not isBlocked()
	if not LadderState.isClimbing() then
		targetHighlight:start(character)
	end
	toolConnections[child] = {
		tool.Activated:Connect(function()
			if not touchHold:isHandlingTouch() then
				startDigging(character)
			end
		end),
		-- Outro dedo que toca e solta não para o que está segurando
		tool.Deactivated:Connect(function()
			if not touchHold:isHolding() then
				stopDigging()
			end
		end),
	}
end

local function unwatchTool(child: Instance)
	local connections = toolConnections[child]
	if not connections then
		return
	end

	stopDigging()
	for _, connection in connections do
		connection:Disconnect()
	end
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

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	table.insert(
		characterConnections,
		humanoid.Died:Connect(function()
			-- Sem isso, o clique segurado na morte continua cavando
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

-- Fora da janela, o soltar do clique não chega
UserInputService.WindowFocusReleased:Connect(stopDigging)
ActionLock.onLocked(stopDigging)
local function refreshTools()
	for tool in toolConnections do
		(tool :: Tool).Enabled = not isBlocked()
	end
end

ActionLock.onChanged(refreshTools)
LadderState.onChanged(function()
	refreshTools()
	local character = player.Character
	if LadderState.isClimbing() then
		stopDigging()
		targetHighlight:stop()
	elseif character and next(toolConnections) ~= nil then
		targetHighlight:start(character)
	end
end)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(stopWatchingCharacter)
LocalDeath.observe(stopWatchingCharacter)
if player.Character then
	watchCharacter(player.Character)
end
