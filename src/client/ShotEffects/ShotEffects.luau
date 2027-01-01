--!strict
-- API pública dos efeitos de tiro: o que aparece e soa a cada disparo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local Impact = require(script.Parent.Impact)
local ImpactSounds = require(script.Parent.ImpactSounds)
local MuzzleFlash = require(script.Parent.MuzzleFlash)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local Tracer = require(script.Parent.Tracer)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponMuzzle = require(script.Parent.WeaponMuzzle)

type Participant = ParticipantModule.Participant

export type Shot = {
	shooter: Participant,
	weaponId: string,
	origin: Vector3,
	impacts: { ShotEffectConfig.ShotImpact }, -- um por projétil
}

local localPlayer = Players.LocalPlayer

local ShotEffects = {}

-- Na 1ª pessoa a arma na tela é a do ViewModel; na 3ª, a Tool
local function findMuzzle(shooter: Participant, weaponId: string): Vector3?
	if shooter == localPlayer then
		local position = ViewModelHands.getMuzzlePosition(weaponId)
		if position then
			return position
		end
	end

	local character = ParticipantModule.getCharacter(shooter)

	return if character then WeaponMuzzle.findInHand(character, weaponId) else nil
end

local function playFlash(shooter: Participant, weaponId: string, scale: number)
	MuzzleFlash.play(function()
		return findMuzzle(shooter, weaponId)
	end, scale)
end

local function getTracerColor(shooter: Participant): Color3
	local team = ParticipantModule.getTeam(shooter)
	for _, settings in TeamConfig.Teams do
		if team and team.Name == settings.Name then
			return settings.HighlightColor
		end
	end

	return ShotEffectConfig.Tracer.NeutralColor
end

local function playTracer(shot: Shot, muzzle: Vector3?, endPoint: Vector3)
	local path = endPoint - shot.origin
	-- Alvo mais perto que a boca da arma: o rastro sairia para trás
	if
		muzzle
		and path.Magnitude > 0
		and (muzzle - shot.origin):Dot(path.Unit) >= path.Magnitude
	then
		return
	end

	Tracer.play(muzzle or shot.origin, endPoint, getTracerColor(shot.shooter))
end

-- O clarão do próprio tiro é separado porque sai mesmo quando não há previsão do impacto
function ShotEffects.playOwnFlash(weaponId: string)
	local item = ViewModelConfig.Items[weaponId]
	local aim = if item and AimDownSightsState.isAiming() then item.Aim else nil
	-- Na luneta a arma não é desenhada, e o clarão ficaria solto no visor
	if aim and aim.HasScope then
		return
	end

	-- No zoom leve a arma não vai ao centro, e o clarão não cobre a mira
	local isCentered = aim ~= nil and not aim.IsHipAim
	playFlash(
		localPlayer,
		weaponId,
		if isCentered then ShotEffectConfig.MuzzleFlash.AimScale else 1
	)
end

-- false para o clarão e o rastro de uma arma que os esconde de quem não atirou
local function isShotVisible(shot: Shot): boolean
	local weapon = WeaponConfig.Weapons[shot.weaponId]

	return shot.shooter == localPlayer or not weapon.HidesShotFromOthers
end

-- Um tiro que o server aceitou, ou o próprio tiro previsto pelo client
function ShotEffects.playShot(shot: Shot)
	local isVisible = isShotVisible(shot)
	if shot.shooter ~= localPlayer and isVisible then
		playFlash(shot.shooter, shot.weaponId, 1)
	end

	local muzzle = findMuzzle(shot.shooter, shot.weaponId)
	for _, impact in shot.impacts do
		if isVisible then
			playTracer(shot, muzzle, impact.EndPoint)
		end

		local style = ShotEffectConfig.Impact.Styles[impact.Surface]
		if style then
			Impact.play(impact.EndPoint, impact.Normal, style)
			-- O intervalo mínimo do ImpactSounds deixa soar só um por disparo
			ImpactSounds.play(impact.EndPoint, style.SoundName)
		end
	end
end

return table.freeze(ShotEffects)
