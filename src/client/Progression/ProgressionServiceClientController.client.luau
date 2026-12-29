--!strict
-- Entrada da progressão no client: acompanha a XP publicada pelo server para mostrar o widget
-- nos ganhos, avisar e tocar o som na subida de nível e pôr o nível no chat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChatLevelPrefix = require(script.Parent.ChatLevelPrefix)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local LevelUpNotification = require(script.Parent.LevelUpNotification)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ProgressionHud = require(script.Parent.ProgressionHud)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local levelUpNotification = LevelUpNotification.new(playerGui)
local hud = ProgressionHud.new(playerGui, function(previousLevel: number, level: number)
	levelUpNotification:show(previousLevel, level)
	StudioSounds.playPersonal(ProgressionConfig.LevelUp.SoundName)
end)

local function readXp(): number?
	return player:GetAttribute(ProgressionConfig.Attributes.Xp) :: number?
end

local previousXp = readXp()

local function onXpChanged()
	local xp = readXp()
	local previous = previousXp
	previousXp = xp
	if not xp then
		hud:hide()
		levelUpNotification:hide()
		return
	end

	-- A primeira publicação é o carregamento dos dados, e não um ganho
	if not previous or xp <= previous then
		return
	end

	hud:show(LevelModule.fromXp(previous), LevelModule.fromXp(xp))
end

player:GetAttributeChangedSignal(ProgressionConfig.Attributes.Xp):Connect(onXpChanged)
ChatLevelPrefix.apply()
