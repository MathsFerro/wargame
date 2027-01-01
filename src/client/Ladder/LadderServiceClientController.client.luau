--!strict
-- Entrada da subida em escada: cria a do personagem ao nascer, avança a cada passo da física e solta
-- no pulo.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LadderClimb = require(script.Parent.LadderClimb)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)

type Life = {
	climb: LadderClimb.LadderClimb,
	diedConnection: RBXScriptConnection,
}

local player = Players.LocalPlayer

local currentLife: Life? = nil

local function endLife()
	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	life.diedConnection:Disconnect()
	life.climb:Destroy()
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	humanoid:WaitForChild("Animator")
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	currentLife = {
		climb = LadderClimb.new(character, humanoid, root),
		diedConnection = humanoid.Died:Connect(endLife),
	}
end

RunService.PreSimulation:Connect(function()
	if currentLife then
		currentLife.climb:step()
	end
end)
UserInputService.JumpRequest:Connect(function()
	if currentLife then
		currentLife.climb:jump()
	end
end)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
