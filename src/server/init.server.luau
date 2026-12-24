--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BodyService = require(script.Body.BodyService)
local DestructibleBlockService = require(script.DestructibleBlock.DestructibleBlockService)
local DirtMoundFactory = require(script.DestructibleBlock.DirtMoundFactory)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local ShovelService = require(script.Shovel.ShovelService)
local TeamService = require(script.Team.TeamService)
local WeaponService = require(script.Weapon.WeaponService)

BodyService.init()
WeaponService.init()
DestructibleBlockService.init()
DirtMoundFactory.create()
ShovelService.init()
-- Por último: cria os personagens, que já precisam encontrar os demais services prontos
TeamService.init()

print(`[{GameConfig.Name}] servidor iniciado`)
