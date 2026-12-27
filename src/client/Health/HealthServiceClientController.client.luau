--!strict
-- Entrada da vida e do escudo no HUD: acompanha o próprio personagem. Quando eles aparecem é
-- decidido pelo HudVisibility.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local HealthHud = require(script.Parent.HealthHud)
local HudVisibility = require(script.Parent.Parent.Hud.HudVisibility)
local ShieldBoxServiceClient = require(script.Parent.Parent.ShieldBox.ShieldBoxServiceClient)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)

local player = Players.LocalPlayer
local hud = HealthHud.new(player:WaitForChild("PlayerGui"))

HudVisibility.observe(function(humanoid, isVisible)
	if humanoid then
		hud:setHealth(humanoid.Health, humanoid.MaxHealth)
	end

	hud:setVisible(isVisible)
end)

local shieldConnection: RBXScriptConnection? = nil

local function watchShield(character: Model)
	if shieldConnection then
		shieldConnection:Disconnect()
	end

	local function refresh()
		hud:setShield(ShieldModule.read(character))
	end

	local attribute = HealthConfig.Shield.CharacterAttribute
	shieldConnection = character:GetAttributeChangedSignal(attribute):Connect(refresh)
	refresh()
end

ShieldBoxServiceClient.onShieldReceived(function()
	hud:playShieldGain()
end)

player.CharacterAdded:Connect(watchShield)
if player.Character then
	watchShield(player.Character)
end
