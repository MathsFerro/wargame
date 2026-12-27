--!strict
-- API pública dos efeitos de tiro: o que aparece e soa a cada disparo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local Impact = require(script.Parent.Impact)
local ImpactSounds = require(script.Parent.ImpactSounds)
local MuzzleFlash = require(script.Parent.MuzzleFlash)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local Tracer = require(script.Parent.Tracer)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponMuzzle = require(script.Parent.WeaponMuzzle)

export type Shot = {
	shooter: Player,
	weaponId: string,
	origin: Vector3,
	endPoint: Vector3,
	normal: Vector3,
	surface: ShotEffectConfig.Surface,
}

local localPlayer = Players.LocalPlayer

local ShotEffects = {}

-- Na 1ª pessoa a arma na tela é a do ViewModel; na 3ª, a Tool
local function findMuzzle(shooter: Player, weaponId: string): Vector3?
	if shooter == localPlayer then
		local position = ViewModelHands.getMuzzlePosition(weaponId)
		if position then
			return position
		end
	end

	local character = shooter.Character

	return if character then WeaponMuzzle.findInHand(character, weaponId) else nil
end

local function playFlash(shooter: Player, weaponId: string, scale: number)
	MuzzleFlash.play(function()
		return findMuzzle(shooter, weaponId)
	end, scale)
end

local function getTracerColor(shooter: Player): Color3
	local team = shooter.Team
	for _, settings in TeamConfig.Teams do
		if team and team.Name == settings.Name then
			return settings.HighlightColor
		end
	end

	return ShotEffectConfig.Tracer.NeutralColor
end

local function playTracer(shot: Shot)
	local muzzle = findMuzzle(shot.shooter, shot.weaponId)
	local path = shot.endPoint - shot.origin
	-- Alvo mais perto que a boca da arma: o rastro sairia para trás
	if
		muzzle
		and path.Magnitude > 0
		and (muzzle - shot.origin):Dot(path.Unit) >= path.Magnitude
	then
		return
	end

	Tracer.play(muzzle or shot.origin, shot.endPoint, getTracerColor(shot.shooter))
end

-- O clarão do próprio tiro é separado porque sai mesmo quando não há previsão do impacto
function ShotEffects.playOwnFlash(weaponId: string)
	local isAiming = AimDownSightsState.isAiming()
	playFlash(localPlayer, weaponId, if isAiming then ShotEffectConfig.MuzzleFlash.AimScale else 1)
end

-- Um tiro que o server aceitou, ou o próprio tiro previsto pelo client
function ShotEffects.playShot(shot: Shot)
	if shot.shooter ~= localPlayer then
		playFlash(shot.shooter, shot.weaponId, 1)
	end
	playTracer(shot)

	local style = ShotEffectConfig.Impact.Styles[shot.surface]
	if not style then
		return
	end

	Impact.play(shot.endPoint, shot.normal, style)
	ImpactSounds.play(shot.endPoint, style.SoundName)
end

return table.freeze(ShotEffects)
