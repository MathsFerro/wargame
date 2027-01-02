--!strict
-- Mostra o efeito do próprio tiro sem esperar o server, que continua decidindo o acerto e o dano.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockDamageTracker = require(script.Parent.Parent.DestructibleBlock.BlockDamageTracker)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotEffects = require(script.Parent.ShotEffects)
local ShotPatternModule = require(ReplicatedStorage.Shared.Modules.ShotPatternModule)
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
	if WeaponConfig.Spread.IsEnabled or LadderState.isClimbing() then
		return
	end

	local impacts: { ShotEffectConfig.ShotImpact } = {}
	-- Somado por bloco, como no server: um quique por tiro
	local blockDamage: { [BasePart]: number } = {}
	for _, direction in ShotPatternModule.getDirections(shot.weapon, shot.direction) do
		local displacement = direction * shot.weapon.Range
		local trace = ShotRayModule.trace(shot.character, shot.origin, displacement)
		table.insert(impacts, {
			EndPoint = trace.EndPoint,
			Normal = trace.Normal,
			Surface = trace.Surface,
		})

		local block = if trace.Part then ConstructionModule.findRoot(trace.Part) else nil
		-- A terra não leva dano de tiro, então não quica
		if
			block
			and BlockHealthModule.isConstruction(block)
			and BlockHealthModule.canBeDamaged(block)
		then
			blockDamage[block] = (blockDamage[block] or 0) + shot.weapon.BlockDamage
		end
	end

	ShotEffects.playShot({
		shooter = localPlayer,
		weaponId = shot.weapon.Id,
		origin = shot.origin,
		impacts = impacts,
	})

	for block, damage in blockDamage do
		BlockDamageTracker.predictHit(block, damage)
	end
end

return table.freeze(ShotPrediction)
