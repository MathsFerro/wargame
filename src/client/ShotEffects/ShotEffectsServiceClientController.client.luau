--!strict
-- Entrada dos efeitos de tiro no client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotEffects = require(script.Parent.ShotEffects)
local ShotEffectsServiceClient = require(script.Parent.ShotEffectsServiceClient)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)

-- O som do tiro dos jogadores chega em um aviso próprio; o dos bots, só por aqui
local function playBotSound(shot: ShotEffects.Shot)
	if not ParticipantModule.isBot(shot.shooter) then
		return
	end

	local character = ParticipantModule.getCharacter(shot.shooter)
	if character then
		WeaponSounds.play(character, shot.weaponId, "Shoot")
	end
end

ShotEffectsServiceClient.onShot(function(shot)
	ShotEffects.playShot(shot)
	playBotSound(shot)
end)
