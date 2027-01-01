--!strict
-- Ciclo de vida dos dados: abre a sessão na entrada e a encerra na saída.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local DataService = require(script.Parent.Parent.Data.DataService)
local LeaderboardService = require(script.Parent.Parent.Leaderboard.LeaderboardService)

local function onPlayerAdded(player: Player)
	DataService.load(player.UserId)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
	-- Permite conferir a contagem enquanto não há tela
	if RunService:IsStudio() then
		print(`[Stats] {player.Name}:`, DataService.getStats(player.UserId))
		print(`[WeaponXp] {player.Name}:`, DataService.getWeaponXp(player.UserId))
	end
	LeaderboardService.publishOnLeave(player.UserId)
	DataService.release(player.UserId)
end)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
