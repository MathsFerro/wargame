--!strict
-- Mostra o efeito do próprio tiro sem esperar o server, que continua decidindo o acerto e o dano.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockDamageTracker = require(script.Parent.Parent.DestructibleBlock.BlockDamageTracker)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ShotEffects = require(script.Parent.ShotEffects)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Shot = {
	character: Model,
	weapon: WeaponConfig.Weapon,
	-- Os mesmos enviados ao server
	origin: Vector3,
	direction: Vector3,
}

local localPlayer = Players.LocalPlayer

local ShotPrediction = {}

function ShotPrediction.play(shot: Shot)
	-- Com o desvio, só o server sabe para onde a bala foi, e o efeito vem dele
	if WeaponConfig.Spread.IsEnabled then
		return
	end

	local displacement = shot.direction * shot.weapon.Range
	local trace = ShotRayModule.trace(shot.character, shot.origin, displacement)

	ShotEffects.playShot({
		shooter = localPlayer,
		weaponId = shot.weapon.Id,
		origin = shot.origin,
		endPoint = trace.EndPoint,
		normal = trace.Normal,
		surface = trace.Surface,
	})

	local part = trace.Part
	if part and BlockHealthModule.canBeDamaged(part) then
		BlockDamageTracker.predictHit(part, shot.weapon.BlockDamage)
	end
end

return table.freeze(ShotPrediction)
