--!strict
-- Entrada das dicas de teclas: cada linha aparece só quando a tecla dela age.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local KeyHintsConfig = require(ReplicatedStorage.Shared.KeyHintsConfig)
local KeyHintsHud = require(script.Parent.KeyHintsHud)
local KeyboardInput = require(script.Parent.Parent.Input.KeyboardInput)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)

local player = Players.LocalPlayer
local hud = KeyHintsHud.new(player:WaitForChild("PlayerGui"))

local isKeyboard = false
-- Falso também antes do primeiro nascimento
local isAlive = false
local lifeConnections: { RBXScriptConnection } = {}

local function refresh()
	-- A trava cobre a tela de loadout e o menu de Settings
	local canShow = isKeyboard and not ActionLock.isLocked()

	for index, line in KeyHintsConfig.Lines do
		hud:setLineVisible(index, canShow and (isAlive or not line.RequiresAlive))
	end
end

local function setAlive(value: boolean)
	isAlive = value
	refresh()
end

local function disconnectLife()
	for _, connection in lifeConnections do
		connection:Disconnect()
	end
	table.clear(lifeConnections)
end

local function onCharacterAdded(character: Model)
	disconnectLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter renascido durante a espera
	if player.Character ~= character then
		return
	end

	table.insert(
		lifeConnections,
		humanoid.Died:Connect(function()
			setAlive(false)
		end)
	)
	-- Queda do mapa: o corpo sai do workspace
	table.insert(
		lifeConnections,
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				setAlive(false)
			end
		end)
	)

	setAlive(humanoid.Health > 0)
end

KeyboardInput.observe(function(value: boolean)
	isKeyboard = value
	refresh()
end)
ActionLock.onChanged(refresh)

LocalDeath.observe(function()
	setAlive(false)
end)
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
	onCharacterAdded(player.Character)
end
