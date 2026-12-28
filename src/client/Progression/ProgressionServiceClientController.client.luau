--!strict
-- Entrada da progressão no client: acompanha a XP publicada pelo server para mostrar o widget
-- nos ganhos, tocar o som na subida de nível e pôr o nível no chat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChatLevelPrefix = require(script.Parent.ChatLevelPrefix)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ProgressionHud = require(script.Parent.ProgressionHud)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local player = Players.LocalPlayer
local hud = ProgressionHud.new(player:WaitForChild("PlayerGui"))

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
		return
	end

	-- A primeira publicação é o carregamento dos dados, e não um ganho
	if not previous or xp <= previous then
		return
	end

	local progress = LevelModule.fromXp(xp)
	local isLevelUp = progress.level > LevelModule.fromXp(previous).level
	hud:show(progress, isLevelUp)
	if isLevelUp then
		StudioSounds.playPersonal(ProgressionConfig.LevelUp.SoundName)
	end
end

player:GetAttributeChangedSignal(ProgressionConfig.Attributes.Xp):Connect(onXpChanged)
ChatLevelPrefix.apply()
