--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimService = require(script.Aim.AimService)
local BodyService = require(script.Body.BodyService)
local DestructibleBlockService = require(script.DestructibleBlock.DestructibleBlockService)
local DirtMoundFactory = require(script.DestructibleBlock.DirtMoundFactory)
local DrawService = require(script.Equipment.DrawService)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local HeldWeaponService = require(script.HeldWeapon.HeldWeaponService)
local ShovelService = require(script.Shovel.ShovelService)
local TeamService = require(script.Team.TeamService)
local WeaponService = require(script.Weapon.WeaponService)

BodyService.init()
DrawService.init()
WeaponService.init()
HeldWeaponService.init()
AimService.init()
DestructibleBlockService.init()
DirtMoundFactory.create()
ShovelService.init()
-- Por último: cria os personagens, que já precisam encontrar os demais services prontos
TeamService.init()

print(`[{GameConfig.Name}] servidor iniciado`)
