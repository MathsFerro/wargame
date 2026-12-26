--!strict
-- Ciclo de vida dos dados: carrega na entrada e grava na saída, no fechamento e periodicamente.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local function onPlayerAdded(player: Player)
	DataService.load(player.UserId)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
	DataService.release(player.UserId)
end)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

game:BindToClose(DataService.saveAll)

while true do
	task.wait(SettingsConfig.Storage.AutoSaveInterval)
	DataService.saveAll()
end
