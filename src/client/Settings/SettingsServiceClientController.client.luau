--!strict
-- Entrada das settings no client: botão, tecla, menu, volumes e salvamento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Cursor = require(script.Parent.Parent.Input.Cursor)
local SettingsButton = require(script.Parent.SettingsButton)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsMenu = require(script.Parent.SettingsMenu)
local SettingsMenuState = require(script.Parent.SettingsMenuState)
local SettingsServiceClient = require(script.Parent.SettingsServiceClient)
local SettingsSlider = require(script.Parent.SettingsSlider)
local SettingsState = require(script.Parent.SettingsState)
local SoundGroups = require(script.Parent.SoundGroups)

-- Na ordem em que aparecem no menu
local SLIDERS = {
	{ name = "MusicVolume", label = "Music" },
	{ name = "SfxVolume", label = "SFX" },
}

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local button = SettingsButton.new(playerGui)
local menu = SettingsMenu.new(playerGui)
local sliders: { [string]: SettingsSlider.SettingsSlider } = {}

local function addSlider(name: string, label: string)
	local slider = menu:addSlider(label, SettingsConfig.Fields[name])
	slider:onChanged(function(value)
		SettingsState.set(name, value)
	end)
	slider:onReleased(function()
		SettingsState.commit(name)
	end)
	sliders[name] = slider
	SoundGroups.applySetting(name, SettingsState.get(name))
end

for _, entry in SLIDERS do
	addSlider(entry.name, entry.label)
end

SettingsState.onChanged(function(name, value)
	SoundGroups.applySetting(name, value)
	local slider = sliders[name]
	if slider then
		slider:setValue(value)
	end
end)
SettingsState.onCommitted(SettingsServiceClient.save)

SettingsMenuState.onChanged(function(isOpen)
	menu:setOpen(isOpen)
	Cursor.setVisible("Settings", isOpen)
end)

button:onPressed(SettingsMenuState.toggle)
menu:onClosePressed(function()
	SettingsMenuState.setOpen(false)
end)

-- isGameProcessed cobre quem está digitando no chat
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if not isGameProcessed and input.KeyCode == SettingsConfig.Menu.ToggleKey then
		SettingsMenuState.toggle()
	end
end)

SoundGroups.watchCharacterSounds()

local loaded = SettingsServiceClient.load()
if loaded then
	SettingsState.applyLoaded(loaded)
end
