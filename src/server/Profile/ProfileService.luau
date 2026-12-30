--!strict
-- Monta o Profile de um jogador a partir dos dados salvos. Só leitura.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local DataService = require(script.Parent.Parent.Data.DataService)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

type RankedWeapon = { Id: string, DisplayName: string }

local function appendSlot(ranking: { RankedWeapon }, slot: WeaponConfig.Slot)
	local weapons: { WeaponConfig.Weapon } = {}
	for _, weapon in WeaponConfig.Weapons do
		if weapon.Slot == slot then
			table.insert(weapons, weapon)
		end
	end
	table.sort(weapons, function(first, second)
		return first.MenuOrder < second.MenuOrder
	end)

	for _, weapon in weapons do
		table.insert(ranking, { Id = weapon.Id, DisplayName = weapon.DisplayName })
	end
end

-- A ordem do catálogo, que desempata a melhor arma
local function createWeaponRanking(): { RankedWeapon }
	local ranking: { RankedWeapon } = {}
	appendSlot(ranking, "Primary")
	appendSlot(ranking, "Secondary")

	local grenade = ThrowableConfig.Throwables.Grenade
	local barbedWire = ConstructionConfig.Catalog.BarbedWire
	table.insert(ranking, { Id = ShovelConfig.ToolName, DisplayName = ShovelConfig.ToolName })
	table.insert(ranking, { Id = grenade.Id, DisplayName = grenade.DisplayName })
	table.insert(ranking, { Id = barbedWire.Id, DisplayName = barbedWire.DisplayName })

	return ranking
end

local weaponRanking = createWeaponRanking()

local function findBestWeapon(killsByWeapon: { [string]: number }): string?
	local bestName: string? = nil
	local bestKills = 0
	for _, weapon in weaponRanking do
		local kills = killsByWeapon[weapon.Id] or 0
		if kills > bestKills then
			bestName = weapon.DisplayName
			bestKills = kills
		end
	end

	return bestName
end

local ProfileService = {}

-- Pausa a thread enquanto os dados carregam
function ProfileService.get(player: Player): ProfileConfig.Response
	local stats = DataService.loadStats(player.UserId)
	local xp = DataService.getXp(player.UserId)
	if not stats or not xp then
		return { Success = false, Message = "Profile is not available" }
	end

	local progress = LevelModule.fromXp(xp)

	return {
		Success = true,
		Message = "",
		Profile = {
			Level = progress.level,
			XpInLevel = progress.xpInLevel,
			XpToNext = progress.xpToNext,
			Kills = stats.Kills,
			Deaths = stats.Deaths,
			Headshots = stats.Headshots,
			BestKillStreak = stats.BestKillStreak,
			Assists = stats.Assists,
			BestWeapon = findBestWeapon(stats.KillsByWeapon),
			Wins = stats.Wins,
			FlagsCaptured = stats.FlagsCaptured,
			BlocksPlaced = stats.BlocksPlaced,
			BlocksDestroyed = stats.BlocksDestroyed,
			PlayTimeSeconds = stats.PlayTimeSeconds,
		},
	}
end

return table.freeze(ProfileService)
