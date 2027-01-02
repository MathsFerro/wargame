--!strict
-- Entrada das settings no client: botão, tecla, menu, volumes, gráficos, sensibilidade, ajudas de
-- mira e salvamento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimAssistConfig = require(ReplicatedStorage.Shared.AimAssistConfig)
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
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

-- Na ordem em que aparecem no menu
local SLIDERS = {
	{ category = "AUDIO", name = "MusicVolume" },
	{ category = "AUDIO", name = "SfxVolume" },
	{ category = "CONTROLS", name = "CameraSensitivity" },
	{ category = "CONTROLS", name = "AimSensitivity" },
}

-- Criadas depois dos controles deslizantes, então ficam abaixo deles na categoria
local CHOICES = {
	{ category = "GRAPHICS", name = "GraphicsQuality", isTouchOnly = false },
	{ category = "CONTROLS", name = "AimAssist", isTouchOnly = true },
}
if AimAssistConfig.AutoFire.IsEnabled then
	table.insert(CHOICES, { category = "CONTROLS", name = "AutoFire", isTouchOnly = true })
end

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

local function addChoice(category: string, name: string)
	local options = SettingsConfig.Choices[name].Options
	local choice = menu:addChoice(category, SettingsConfig.Texts[name], options)
	choice:onSelected(function(value)
		SettingsState.set(name, value)
		SettingsState.commit(name)
	end)
	choice:setValue(SettingsState.get(name) :: string)
	choices[name] = choice
end

for _, entry in CHOICES do
	addChoice(entry.category, entry.name)
end

TouchInput.observe(function(isTouch)
	for _, entry in CHOICES do
		choices[entry.name]:setVisible(isTouch or not entry.isTouchOnly)
	end
end)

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
