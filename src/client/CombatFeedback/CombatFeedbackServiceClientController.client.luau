--!strict
-- Entrada do aviso de acerto e de dano no client: números, vinheta, arcos e som.
-- O marcador e o som do acerto ficam com a arma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local CombatFeedbackServiceClient = require(script.Parent.CombatFeedbackServiceClient)
local DamageNumbers = require(script.Parent.DamageNumbers)
local DamageVignette = require(script.Parent.DamageVignette)
local DirectionArcs = require(script.Parent.DirectionArcs)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- O jogo não mostra a barra de vida padrão do Roblox
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)

-- Tela própria: a da mira é desligada na morte. Cobre a janela inteira
local screen = Instance.new("ScreenGui")
screen.Name = "DamageFeedback"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.None
screen.Parent = playerGui

local vignette = DamageVignette.new(screen)
local arcs = DirectionArcs.new(ScreenScaleModule.createRoot(screen))
local numbers = DamageNumbers.new(playerGui)

local function isAlive(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
end

local function clear()
	numbers:clear()
	vignette:clear()
	arcs:clear()
end

local function watchCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- A conexão acaba junto com o Humanoid
	humanoid.Died:Connect(clear)
end

WeaponServiceClient.onHitConfirmed(function(hit)
	if isAlive() then
		numbers:add(hit)
	end
end)

-- O som do golpe fatal toca mesmo que a morte já tenha chegado
CombatFeedbackServiceClient.onDamageTaken(function(attacker, damage, attackerPosition)
	WeaponSounds.playDamageTaken()
	if not isAlive() then
		return
	end

	vignette:flash(damage)
	if attacker and attackerPosition then
		arcs:show(attacker, attackerPosition)
	end
end)

player.CharacterAdded:Connect(watchCharacter)
player.CharacterRemoving:Connect(clear)
if player.Character then
	watchCharacter(player.Character)
end
