--!strict
-- Entrada da vida no HUD: acompanha o próprio Humanoid. Quando ela aparece é decidido pelo
-- HudVisibility.

local Players = game:GetService("Players")

local HealthHud = require(script.Parent.HealthHud)
local HudVisibility = require(script.Parent.Parent.Hud.HudVisibility)

local player = Players.LocalPlayer
local hud = HealthHud.new(player:WaitForChild("PlayerGui"))

HudVisibility.observe(function(humanoid, isVisible)
	if humanoid then
		hud:setHealth(humanoid.Health, humanoid.MaxHealth)
	end

	hud:setVisible(isVisible)
end)
