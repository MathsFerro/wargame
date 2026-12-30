--!strict
-- Entrada da loja: botão, tecla, janela e a convivência com os outros menus e com a partida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MatchState = require(script.Parent.Parent.Match.MatchState)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local ShopButton = require(script.Parent.ShopButton)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopMenu = require(script.Parent.ShopMenu)
local ShopMenuState = require(script.Parent.ShopMenuState)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local button = ShopButton.new(playerGui)
local menu = ShopMenu.new(playerGui)

-- No intervalo e no loading a loja não abre
local function isBlocked(): boolean
	return MatchState.isIntermission() or workspace:GetAttribute(MapConfig.LoadingAttribute) ~= nil
end

local function toggle()
	if ShopMenuState.isOpen() then
		ShopMenuState.setOpen(false)
		return
	end

	if isBlocked() then
		return
	end

	SettingsMenuState.setOpen(false)
	ShopMenuState.setOpen(true)
end

local function closeIfBlocked()
	if isBlocked() then
		ShopMenuState.setOpen(false)
	end
end

ShopMenuState.onChanged(function(isOpen)
	menu:setOpen(isOpen)
	Cursor.setVisible("Shop", isOpen)
	ActionLock.set("Shop", isOpen)
end)

button:onPressed(toggle)
menu:onClosePressed(function()
	ShopMenuState.setOpen(false)
end)

SettingsMenuState.onChanged(function(isSettingsOpen)
	if isSettingsOpen then
		ShopMenuState.setOpen(false)
	end
end)
MatchState.onChanged(closeIfBlocked)
workspace:GetAttributeChangedSignal(MapConfig.LoadingAttribute):Connect(closeIfBlocked)

-- isGameProcessed cobre quem está digitando no chat
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if not isGameProcessed and input.KeyCode == ShopConfig.ToggleKey then
		toggle()
	end
end)
