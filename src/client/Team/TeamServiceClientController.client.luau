--!strict
-- Entrada dos times no client: contorno dos aliados e botão de troca.

local Players = game:GetService("Players")

local AllyHighlights = require(script.Parent.AllyHighlights)
local TeamServiceClient = require(script.Parent.TeamServiceClient)
local TeamSwitchButton = require(script.Parent.TeamSwitchButton)

AllyHighlights.new()

local button = TeamSwitchButton.new(Players.LocalPlayer:WaitForChild("PlayerGui"))
button:onPressed(function()
	local response = TeamServiceClient.switchTeam()
	if not response.Success then
		button:showMessage(response.Message)
	end
end)
