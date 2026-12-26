--!strict
-- Entrada das settings no client: botão, tecla, menu, volumes, gráficos, sensibilidade e
-- salvamento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local CameraSensitivity = require(script.Parent.CameraSensitivity)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local GraphicsQuality = require(script.Parent.GraphicsQuality)
local SettingsButton = require(script.Parent.SettingsButton)
local SettingsChoice = require(script.Parent.SettingsChoice)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsMenu = require(script.Parent.SettingsMenu)
local SettingsMenuState = require(script.Parent.SettingsMenuState)
local SettingsServiceClient = require(script.Parent.SettingsServiceClient)
local SettingsSlider = require(script.Parent.SettingsSlider)
local SettingsState = require(script.Parent.SettingsState)
local SoundGroups = require(script.Parent.SoundGroups)

-- Na ordem em que aparecem no menu
local SLIDERS = {
	{ category = "AUDIO", name = "MusicVolume" },
	{ category = "AUDIO", name = "SfxVolume" },
	{ category = "CONTROLS", name = "CameraSensitivity" },
	{ category = "CONTROLS", name = "AimSensitivity" },
}

local CHOICES = { "GraphicsQuality" }

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local button = SettingsButton.new(playerGui)
local menu = SettingsMenu.new(playerGui)
local sliders: { [string]: SettingsSlider.SettingsSlider } = {}
local choices: { [string]: SettingsChoice.SettingsChoice } = {}

local function addSlider(category: string, name: string)
	local slider = menu:addSlider(category, SettingsConfig.Texts[name], SettingsConfig.Fields[name])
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
	addSlider(entry.category, entry.name)
end

local function addChoice(name: string)
	local choice = menu:addChoice(SettingsConfig.Texts[name], SettingsConfig.Choices[name].Options)
	choice:onSelected(function(value)
		SettingsState.set(name, value)
		SettingsState.commit(name)
	end)
	choice:setValue(SettingsState.get(name) :: string)
	choices[name] = choice
end

for _, name in CHOICES do
	addChoice(name)
end

SettingsState.onChanged(function(name, value)
	SoundGroups.applySetting(name, value)
	GraphicsQuality.applySetting(name)
	local slider = sliders[name]
	if slider then
		slider:setValue(value :: number)
	end
	local choice = choices[name]
	if choice then
		choice:setValue(value :: string)
	end
end)
SettingsState.onCommitted(SettingsServiceClient.save)

SettingsMenuState.onChanged(function(isOpen)
	menu:setOpen(isOpen)
	Cursor.setVisible("Settings", isOpen)
	ActionLock.set("Settings", isOpen)
end)

button:onPressed(SettingsMenuState.toggle)
menu:onClosePressed(function()
	SettingsMenuState.setOpen(false)
end)
menu:onResetPressed(SettingsState.reset)

-- isGameProcessed cobre quem está digitando no chat
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if not isGameProcessed and input.KeyCode == SettingsConfig.Menu.ToggleKey then
		SettingsMenuState.toggle()
	end
end)

SoundGroups.watchCharacterSounds()
-- Os PlayerScripts podem demorar: não segura o carregamento das settings
task.spawn(CameraSensitivity.install)

local loaded = SettingsServiceClient.load()
if loaded then
	SettingsState.applyLoaded(loaded)
end
