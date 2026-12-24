--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleBlockService = require(script.DestructibleBlock.DestructibleBlockService)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local PickaxeService = require(script.Pickaxe.PickaxeService)
local TeamService = require(script.Team.TeamService)
local WeaponService = require(script.Weapon.WeaponService)

WeaponService.init()
DestructibleBlockService.init()
PickaxeService.init()
-- Por último: cria os personagens, que já precisam encontrar os demais services prontos
TeamService.init()

print(`[{GameConfig.Name}] servidor iniciado`)
